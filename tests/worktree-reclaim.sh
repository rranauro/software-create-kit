#!/usr/bin/env bash
set -uo pipefail

# Every behaviour of worktree-reclaim's branch accounting is asserted here
# against a throwaway repository built from scratch, with `gh` stubbed on PATH
# so GitHub's answers are fixtures rather than network calls.
#
# The stub is the point rather than a convenience. The defect guarded here
# is that a squash-merge and unpushed work produce an identical local refusal,
# so the only test that separates them asks the side that received the push —
# and a fixture is the only way to hold that answer still while asserting both.

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SCRIPT="$ROOT/plugins/build/agent-scripts/worktree-reclaim.sh"
ORIG_PATH="$PATH"

passed=0
failed=0
current=""

# --- assertions ---------------------------------------------------------

ok()   { echo "  ok   $current — $1"; passed=$((passed + 1)); }
bad()  { echo "  FAIL $current — $1" >&2; failed=$((failed + 1)); }

assert_has() { # haystack needle label
  case "$1" in
    *"$2"*) ok "$3" ;;
    *)      bad "$3"; printf '       expected to find: %s\n' "$2" >&2
            printf '       in:\n%s\n' "$1" | sed 's/^/         /' >&2 ;;
  esac
}

assert_lacks() { # haystack needle label
  case "$1" in
    *"$2"*) bad "$3"; printf '       expected NOT to find: %s\n' "$2" >&2
            printf '       in:\n%s\n' "$1" | sed 's/^/         /' >&2 ;;
    *)      ok "$3" ;;
  esac
}

assert_exit_ok() { # status label
  if [ "$1" -eq 0 ]; then ok "$2"
  else bad "$2"; printf '       exit status %s, expected 0\n' "$1" >&2; fi
}

assert_exit_fail() { # status label
  if [ "$1" -ne 0 ]; then ok "$2"
  else bad "$2"; printf '       exit status 0, expected non-zero\n' >&2; fi
}

assert_eq() { # actual expected label
  if [ "$1" = "$2" ]; then ok "$3"
  else bad "$3"; printf '       read: %s\n       expected: %s\n' "$1" "$2" >&2; fi
}

assert_missing_path() { # path label
  if [ -e "$1" ]; then bad "$2"; printf '       still on disk: %s\n' "$1" >&2
  else ok "$2"; fi
}

assert_present_path() { # path label
  if [ -e "$1" ]; then ok "$2"
  else bad "$2"; printf '       gone from disk: %s\n' "$1" >&2; fi
}

assert_branch_gone() { # branch label
  if git -C "$MAIN" show-ref --verify --quiet "refs/heads/$1"
  then bad "$2"; printf '       branch still exists: %s\n' "$1" >&2
  else ok "$2"; fi
}

assert_branch_kept() { # branch label
  if git -C "$MAIN" show-ref --verify --quiet "refs/heads/$1"
  then ok "$2"
  else bad "$2"; printf '       branch was deleted: %s\n' "$1" >&2; fi
}

# --- sandbox ------------------------------------------------------------

new_sandbox() {
  current="$1"
  echo "==> $current"
  # -P: mktemp hands back /var/... on macOS while git reports /private/var/...,
  # and every path assertion below compares the two.
  SANDBOX="$(cd "$(mktemp -d)" && pwd -P)"
  MAIN="$SANDBOX/main"

  # `git init -b` is 2.28+; this repo has to build its sandbox on whatever git
  # the runner ships, so the default branch is named the long way round.
  git init -q --bare "$SANDBOX/remote.git"
  git -C "$SANDBOX/remote.git" symbolic-ref HEAD refs/heads/main
  git clone -q "$SANDBOX/remote.git" "$MAIN" 2>/dev/null
  git -C "$MAIN" symbolic-ref HEAD refs/heads/main
  git -C "$MAIN" config user.email test@example.com
  git -C "$MAIN" config user.name "Test"

  mkdir -p "$MAIN/storage"
  echo x > "$MAIN/storage/.keep"
  echo hello > "$MAIN/README.md"
  git -C "$MAIN" add -A
  git -C "$MAIN" commit -qm initial
  git -C "$MAIN" push -q origin main
  mkdir -p "$MAIN/.claude/worktrees"

  GH_FIXTURES="$SANDBOX/fixtures"
  mkdir -p "$GH_FIXTURES" "$SANDBOX/bin"
  cat > "$SANDBOX/bin/gh" <<'GH'
#!/usr/bin/env bash
# Answers `gh api repos/{owner}/{repo}/commits/<sha>/pulls` from a fixture
# keyed by the queried sha — that is what the real endpoint is keyed on,
# regardless of any branch name or headRefOid the fixture also carries.
if [ "$1" = "api" ]; then
  path="$2"
  sha="${path#*/commits/}"; sha="${sha%/pulls}"
  f="$GH_FIXTURES/$sha.json"
  if [ -f "$f" ]; then cat "$f"; exit 0; fi
  printf '{"message":"No commit found for SHA: %s","status":"422"}' "$sha"
  exit 1
fi
echo '[]'
GH
  chmod +x "$SANDBOX/bin/gh"
  export GH_FIXTURES
  export PATH="$SANDBOX/bin:$ORIG_PATH"
}

end_sandbox() {
  PATH="$ORIG_PATH"
  [ -n "${SANDBOX:-}" ] && chmod -R u+rwX "$SANDBOX" 2>/dev/null
  rm -rf "$SANDBOX"
}

# --- fixtures -----------------------------------------------------------

add_worktree() { # branch -> a worktree with one commit on top of main
  local branch="$1" wt="$MAIN/.claude/worktrees/$1"
  git -C "$MAIN" worktree add -q "$wt" -b "$branch" main
  echo "$branch" > "$wt/file.txt"
  git -C "$wt" add -A
  git -C "$wt" commit -qm "work on $branch"
}

push_branch() { git -C "$MAIN" push -q origin "$1"; }

# A PR fixture, keyed on the sha it answers for — the real endpoint is keyed on
# the commit, not the branch name. state is "open"/"closed" (the REST API's own
# spelling); merged_at is a quoted ISO timestamp or the literal null. An
# optional 5th arg sets headRefOid to something other than the queried sha, to
# prove the new accounting never reads it, and a 6th carries the PR's labels as
# a comma-separated list. The PR's head ref is the local branch whose tip the
# sha is when the fixture is written — the branch's own PR — unless a 7th
# argument names another.
pr_fixture() { # sha number state merged_at [unrelated_head_ref_oid] [labels] [head_ref]
  local head="${5:-$1}" labels="" name ref="${7:-}"
  local OLDIFS="$IFS"; IFS=','
  for name in ${6:-}; do labels="${labels:+$labels,}{\"name\":\"$name\"}"; done
  IFS="$OLDIFS"
  [ -n "$ref" ] || ref="$(git -C "$MAIN" for-each-ref --points-at "$1" \
    --format='%(refname:short)' refs/heads | head -n 1)"
  cat > "$GH_FIXTURES/$1.json" <<EOF
[{"number":$2,"state":"$3","merged_at":$4,"headRefOid":"$head","head":{"ref":"$ref"},"labels":[$labels],"url":"https://example.test/pull/$2"}]
EOF
}

tip() { git -C "$MAIN" rev-parse "refs/heads/$1"; }

# Two leftovers of the kind a worktree's setup leaves — symlinks back into the
# main checkout, as Claude Code's `worktree.symlinkDirectories` makes — and the
# deletion the second one causes for the worktree's whole life.
wire_setup_artifacts() { # branch
  local wt="$MAIN/.claude/worktrees/$1"
  ln -s "$MAIN/README.md" "$wt/credentials.local"   # untracked symlink
  rm -rf "$wt/storage"
  ln -s "$MAIN/storage" "$wt/storage"               # symlink over a tracked dir
}

# A cache directory whose writer left it non-traversable, which is what defeats
# a bare `rm -rf` and leaves the husk the sweep existed to remove.
leave_unreadable_husk() { # branch
  local wt="$MAIN/.claude/worktrees/$1"
  mkdir -p "$wt/tmp/cache/bootsnap"
  echo junk > "$wt/tmp/cache/bootsnap/data"
  chmod 000 "$wt/tmp/cache/bootsnap"
}

run() { # args... -> runs the script against $MAIN with stdin closed
  "$SCRIPT" --repo "$MAIN" \
            --worktree-root "$MAIN/.claude/worktrees" "$@" </dev/null 2>&1
}

# ========================================================================
# AC1 · A named target and a sweep reclaim by the same rules, with the same
#       treatment of setup-artifact leftovers and non-traversable husks.
# ========================================================================

new_sandbox "AC1 target and sweep agree"
add_worktree alpha
push_branch alpha
pr_fixture "$(tip alpha)" 11 closed '"2024-01-01T00:00:00Z"'
wire_setup_artifacts alpha
add_worktree beta
push_branch beta
pr_fixture "$(tip beta)" 12 closed '"2024-01-01T00:00:00Z"'
wire_setup_artifacts beta

# The same worktree, reached both ways. Identical lines is the assertion — a
# weaker one would not catch the two paths drifting apart, which is the defect.
sweep_verdict="$(run --all | grep '^verdict	beta	')"
target_verdict="$(run --target beta | grep '^verdict	beta	')"
if [ "$sweep_verdict" = "$target_verdict" ]; then ok "same verdict from a sweep and a named target"
else bad "same verdict from a sweep and a named target"
     printf '       sweep:  %s\n       target: %s\n' "$sweep_verdict" "$target_verdict" >&2; fi

assert_has "$sweep_verdict" "reclaim" "setup-artifact leftovers do not read as work"
assert_lacks "$sweep_verdict" "hold" "a symlink over a tracked dir is not uncommitted work"

# A named target touches only its target.
run --target beta --act >/dev/null
assert_missing_path "$MAIN/.claude/worktrees/beta" "a named target is reclaimed"
assert_present_path "$MAIN/.claude/worktrees/alpha" "a named target leaves every other worktree alone"
end_sandbox

new_sandbox "AC1 husk sweep"
add_worktree alpha
push_branch alpha
pr_fixture "$(tip alpha)" 11 closed '"2024-01-01T00:00:00Z"'
leave_unreadable_husk alpha
# A husk git no longer names, left non-traversable by whatever wrote it. This is
# the case a bare `rm -rf` fails on — it cannot descend into the directory to
# delete what is under it, so it aborts on the directory itself and leaves the
# husk the sweep existed to remove.
mkdir -p "$MAIN/.claude/worktrees/999-husk/tmp/cache"
echo junk > "$MAIN/.claude/worktrees/999-husk/tmp/cache/data"
chmod 000 "$MAIN/.claude/worktrees/999-husk/tmp/cache"
out="$(run --all --act)"
assert_missing_path "$MAIN/.claude/worktrees/alpha" "a non-traversable cache does not survive removal"
assert_missing_path "$MAIN/.claude/worktrees/999-husk" "nor does a non-traversable husk survive the sweep"
assert_has "$out" "swept	$MAIN/.claude/worktrees/999-husk" "the sweep is reported"
end_sandbox

# ========================================================================
# AC2 · A branch is deleted only where GitHub accounts for its tip,
#       established by asking rather than inferred from a refusal.
# ========================================================================

new_sandbox "AC2 squash-merge, tip accounted"
add_worktree alpha
# Deliberately NOT pushed to any remote ref, and main has moved on with an
# unrelated commit — exactly the shape a squash-merge leaves behind. Every
# local test (`git branch -d`, `rev-list --not --remotes`) reads this as
# unmerged. The fixture is keyed on the branch's own tip — what the new code
# actually queries — and carries a headRefOid that DIFFERS from it: the
# accounting must reach the right answer without ever reading that field.
pr_fixture "$(tip alpha)" 11 closed '"2024-01-01T00:00:00Z"' \
  "deadbeefdeadbeefdeadbeefdeadbeefdeadbeef"
out="$(run --all --act)"
assert_branch_gone alpha "a squash-merged branch is deleted on GitHub's answer"
assert_has "$out" "branch-deleted	alpha" "the deletion is reported"
end_sandbox

new_sandbox "AC2 closed PR counts"
add_worktree alpha
pr_fixture "$(tip alpha)" 11 closed null
run --all --act >/dev/null
assert_branch_gone alpha "a closed, unmerged PR whose commit GitHub has still accounts for it"
end_sandbox

new_sandbox "AC2 open PR does not count"
add_worktree alpha
push_branch alpha
pr_fixture "$(tip alpha)" 11 open null
run --all --act >/dev/null
assert_branch_kept alpha "an open PR is not a terminal state, so the branch stays"
end_sandbox

# ========================================================================
# AC3 · A branch holding commits the remote has never received is never
#       deleted, whatever its PR state, and is reported.
# ========================================================================

new_sandbox "AC3 unpushed commits above a merged PR"
add_worktree alpha
received="$(tip alpha)"
echo more > "$MAIN/.claude/worktrees/alpha/extra.txt"
git -C "$MAIN/.claude/worktrees/alpha" add -A
git -C "$MAIN/.claude/worktrees/alpha" commit -qm "committed but never pushed"
# GitHub received the earlier tip, not this one — the fixture is keyed on
# $received, so a lookup by the current (moved-on) tip finds nothing. Locally
# this is the identical refusal a squash-merge produces; the two are now
# separated by asking about the exact commit at HEAD, not by comparing oids.
pr_fixture "$received" 11 closed '"2024-01-01T00:00:00Z"'
out="$(run --all --act)"
assert_branch_kept alpha "commits GitHub never received are not destroyed"
assert_has "$out" "branch-kept	alpha" "the kept branch is reported so it cannot accumulate unseen"
assert_lacks "$out" "ahead of" "the reason never claims an ahead/behind relationship the run did not test"
end_sandbox

new_sandbox "AC3 unpushed commits with no PR at all"
add_worktree alpha
out="$(run --all --act)"
assert_branch_kept alpha "a never-pushed branch with no PR keeps its commits"
assert_has "$out" "branch-kept	alpha" "and is reported"
end_sandbox

new_sandbox "AC3 GitHub unreachable fails safe"
add_worktree alpha
cat > "$SANDBOX/bin/gh" <<'GH'
#!/usr/bin/env bash
echo "error connecting to api.github.com" >&2
exit 1
GH
chmod +x "$SANDBOX/bin/gh"
out="$(run --all --act)"
assert_branch_kept alpha "an unanswered question is not an accounted tip"
assert_has "$out" "branch-kept	alpha" "and the reason is reported"
end_sandbox

# ========================================================================
# AC4 · A worktree whose branch never had a pull request is reclaimed by a
#       sweep a person confirms.
# ========================================================================

new_sandbox "AC4 no PR ever"
add_worktree alpha
out="$(run --all --act)"
assert_missing_path "$MAIN/.claude/worktrees/alpha" "the directory is reclaimed without a PR"
assert_branch_kept alpha "while its unaccounted branch survives"
assert_has "$out" "removed	" "the removal is reported"
end_sandbox

new_sandbox "AC4 no PR but the tip is on a remote ref"
add_worktree alpha
push_branch alpha
run --all --act >/dev/null
assert_missing_path "$MAIN/.claude/worktrees/alpha" "the directory is reclaimed"
assert_branch_gone alpha "a tip present on a remote ref accounts for the branch"
end_sandbox

# ========================================================================
# AC5 · A worktree someone is working in is never removed, and the skip is
#       reported with its reason.
# ========================================================================

new_sandbox "AC5 uncommitted work is never eaten"
add_worktree alpha
push_branch alpha
pr_fixture "$(tip alpha)" 11 closed '"2024-01-01T00:00:00Z"'
echo "half-finished" >> "$MAIN/.claude/worktrees/alpha/file.txt"
echo "scratch" > "$MAIN/.claude/worktrees/alpha/notes.md"
out="$(run --all --act)"
assert_present_path "$MAIN/.claude/worktrees/alpha" "a dirty worktree is left alone"
assert_branch_kept alpha "and its branch is left alone with it"
assert_has "$out" "held	" "the skip is reported"
assert_has "$out" "uncommitted" "the skip carries its reason"
end_sandbox

new_sandbox "AC5 a locked worktree is busy"
add_worktree alpha
push_branch alpha
pr_fixture "$(tip alpha)" 11 closed '"2024-01-01T00:00:00Z"'
git -C "$MAIN" worktree lock --reason "running the app" "$MAIN/.claude/worktrees/alpha"
out="$(run --all --act)"
assert_present_path "$MAIN/.claude/worktrees/alpha" "a locked worktree is left alone"
assert_has "$out" "held	" "the skip is reported"
end_sandbox

new_sandbox "a confirmed sweep reclaims any free worktree"
add_worktree alpha
out="$(run --all --act)"
assert_has "$out" "verdict	alpha	$MAIN/.claude/worktrees/alpha	reclaim-keep-branch	clean" \
  "a clean worktree with no PR reads as reclaim-keep-branch"
assert_missing_path "$MAIN/.claude/worktrees/alpha" "and is reclaimed"
assert_branch_kept alpha "with its unaccounted branch kept"
end_sandbox

new_sandbox "a named target reclaims any free worktree"
add_worktree alpha
out="$(run --target alpha --act)"
assert_has "$out" "verdict	alpha	$MAIN/.claude/worktrees/alpha	reclaim-keep-branch	clean" \
  "a clean worktree with no PR reads as reclaim-keep-branch"
assert_missing_path "$MAIN/.claude/worktrees/alpha" "and is reclaimed"
assert_branch_kept alpha "with its unaccounted branch kept"
end_sandbox

new_sandbox "a lock holds in either mode"
add_worktree alpha
push_branch alpha
pr_fixture "$(tip alpha)" 11 closed '"2024-01-01T00:00:00Z"'
git -C "$MAIN" worktree lock --reason "running the app" "$MAIN/.claude/worktrees/alpha"
out="$(run --all --act)"
assert_has "$out" "held	$MAIN/.claude/worktrees/alpha	locked: running the app" \
  "a confirmed sweep holds a locked, finished worktree"
out="$(run --target alpha --act)"
assert_has "$out" "held	$MAIN/.claude/worktrees/alpha	locked: running the app" \
  "and so does a named target"
assert_present_path "$MAIN/.claude/worktrees/alpha" "the worktree survives both"
assert_branch_kept alpha "and so does its branch"
end_sandbox

# ========================================================================
# A branch whose worktree went some other way is still a sweep candidate,
# decided by the same accounting as a worktree's branch.
# ========================================================================

add_branch() { # branch -> a local branch one commit past main, with no worktree
  add_worktree "$1"
  git -C "$MAIN" worktree remove --force "$MAIN/.claude/worktrees/$1"
}

new_sandbox "a worktree-less branch GitHub accounts for is deleted"
add_branch alpha
pr_fixture "$(tip alpha)" 11 closed '"2024-01-01T00:00:00Z"'
add_branch beta
out="$(run --all --act)"
assert_branch_gone alpha "a merged branch with no worktree is deleted"
assert_has "$out" "branch-deleted	alpha" "and the deletion is reported"
assert_branch_kept beta "a branch GitHub never received is kept"
assert_has "$out" "branch-kept	beta	no PR and tip" "and reported with its reason"
assert_branch_kept main "the checked-out branch is never a candidate"
end_sandbox

new_sandbox "worktree-less branches appear in the verdicts without --act"
add_branch alpha
pr_fixture "$(tip alpha)" 11 closed '"2024-01-01T00:00:00Z"'
add_branch beta
out="$(run --all)"
assert_has "$out" "verdict	alpha		reclaim	no worktree	PR #11" \
  "an accounted branch reads as reclaim with no path"
assert_has "$out" "verdict	beta		reclaim-keep-branch	no worktree	no PR" \
  "an unaccounted one reads as reclaim-keep-branch"
assert_branch_kept alpha "and nothing is deleted without --act"
end_sandbox

new_sandbox "the remote's default branch is never a candidate"
git -C "$MAIN" remote set-head origin main
git -C "$MAIN" checkout -q -b other
pr_fixture "$(tip main)" 1 closed '"2024-01-01T00:00:00Z"'
out="$(run --all --act)"
assert_branch_kept main "a default branch whose tip a merged PR carries is kept"
assert_lacks "$out" "	main	" "and is not even considered"
end_sandbox

new_sandbox "a clone with no origin/HEAD asks the remote for its default"
git -C "$MAIN" remote set-head origin -d 2>/dev/null
git -C "$MAIN" checkout -q -b other
pr_fixture "$(tip main)" 1 closed '"2024-01-01T00:00:00Z"'
out="$(run --all --act)"
assert_branch_kept main "the default branch is found without a local origin/HEAD"
assert_lacks "$out" "	main	" "and is not considered"
end_sandbox

new_sandbox "a default nothing can name sweeps no bare branch"
git -C "$MAIN" remote set-url origin "$SANDBOX/nowhere.git"
git -C "$MAIN" checkout -q -b other
pr_fixture "$(tip main)" 1 closed '"2024-01-01T00:00:00Z"'
add_branch alpha
pr_fixture "$(tip alpha)" 11 closed '"2024-01-01T00:00:00Z"'
out="$(run --all --act)"
assert_branch_kept main "a branch that may be the default is never deleted"
assert_branch_kept alpha "so the bare-branch sweep does not run at all"
end_sandbox

new_sandbox "the branch pass leaves worktree branches and named targets alone"
add_branch alpha
pr_fixture "$(tip alpha)" 11 closed '"2024-01-01T00:00:00Z"'
add_worktree beta
echo dirty > "$MAIN/.claude/worktrees/beta/dirty.txt"
pr_fixture "$(tip beta)" 12 closed '"2024-01-01T00:00:00Z"'
add_worktree gamma
push_branch gamma
pr_fixture "$(tip gamma)" 13 closed '"2024-01-01T00:00:00Z"'
run --target gamma --act >/dev/null
assert_branch_kept alpha "a named target sweeps no other branch"
out="$(run --all --act)"
assert_branch_kept beta "a held worktree keeps its branch"
assert_lacks "$out" "branch-deleted	beta" "and the branch pass does not reach it"
assert_branch_gone alpha "while the sweep takes the worktree-less one"
end_sandbox

new_sandbox "a worktree-less branch on an open PR is kept"
add_branch alpha
pr_fixture "$(tip alpha)" 11 open null "" kit-hold
out="$(run --all --act)"
assert_branch_kept alpha "a branch whose PR is open is kept, label or no label"
assert_has "$out" "verdict	alpha		reclaim-keep-branch	no worktree	PR #11 is OPEN" \
  "by the branch rule alone"
assert_lacks "$out" "held		" "with no directory reported held"
end_sandbox

new_sandbox "a branch its worktree's removal kept is reported once"
add_worktree alpha
push_branch alpha
pr_fixture "$(tip alpha)" 11 open null
out="$(run --all --act)"
if [ "$(printf '%s\n' "$out" | grep -c '^branch-kept	alpha	')" -eq 1 ]
then ok "the branch pass does not ask again about a branch the loop decided"
else bad "the branch pass does not ask again about a branch the loop decided"
     printf '%s\n' "$out" | sed 's/^/         /' >&2; fi
end_sandbox

# ========================================================================
# AC6 · A sweep asks nothing and still reports every removal and every hold.
# ========================================================================

new_sandbox "AC6 a sweep reports everything"
add_worktree alpha; push_branch alpha
pr_fixture "$(tip alpha)" 11 closed '"2024-01-01T00:00:00Z"'
add_worktree beta;  push_branch beta
pr_fixture "$(tip beta)" 12 open null
add_worktree gamma
echo dirty > "$MAIN/.claude/worktrees/gamma/dirty.txt"
# stdin is closed by `run`, so a prompt would fail rather than hang.
out="$(run --all --act)"
assert_has "$out" "removed	$MAIN/.claude/worktrees/alpha" "the reclaimed worktree is reported"
assert_has "$out" "branch-deleted	alpha" "the deleted branch is reported"
assert_has "$out" "removed	$MAIN/.claude/worktrees/beta" "an open PR's clean worktree is reclaimed"
assert_has "$out" "branch-kept	beta" "and its branch is reported as kept"
assert_has "$out" "held	$MAIN/.claude/worktrees/gamma" "the dirty worktree is reported as held"
end_sandbox

new_sandbox "AC6 orphan husks are swept by a sweep over everything"
add_worktree alpha
push_branch alpha
pr_fixture "$(tip alpha)" 11 closed '"2024-01-01T00:00:00Z"'
# A husk from a previous run: a directory git no longer names.
mkdir -p "$MAIN/.claude/worktrees/999-orphan/tmp"
echo junk > "$MAIN/.claude/worktrees/999-orphan/tmp/x"
out="$(run --all --act)"
assert_missing_path "$MAIN/.claude/worktrees/999-orphan" "a husk git does not name is swept"
assert_has "$out" "orphan	$MAIN/.claude/worktrees/999-orphan" "the orphan is reported"
end_sandbox

new_sandbox "AC6 without a declared root, no directory is ever listed"
add_worktree alpha
push_branch alpha
pr_fixture "$(tip alpha)" 11 closed '"2024-01-01T00:00:00Z"'
mkdir -p "$MAIN/.claude/worktrees/someone-elses-repo"
echo precious > "$MAIN/.claude/worktrees/someone-elses-repo/data"
out="$("$SCRIPT" --repo "$MAIN" --all --act </dev/null 2>&1)"
assert_present_path "$MAIN/.claude/worktrees/someone-elses-repo" \
  "an undeclared root leaves unlisted directories untouched"
assert_lacks "$out" "orphan	" "and proposes no orphans it cannot vouch for"
end_sandbox

# ========================================================================
# AC7 · Where a project owns worktree teardown, its own remove command runs
#       instead of a raw `git worktree remove`.
# ========================================================================

new_sandbox "AC7 the project's remove command is used"
add_worktree alpha
push_branch alpha
pr_fixture "$(tip alpha)" 11 closed '"2024-01-01T00:00:00Z"'
cat > "$SANDBOX/bin/project-remove" <<GH
#!/usr/bin/env bash
echo "\$@" > "$SANDBOX/remove-was-called"
git -C "$MAIN" worktree remove --force "\$2"
GH
chmod +x "$SANDBOX/bin/project-remove"
"$SCRIPT" --repo "$MAIN" --remove-cmd 'project-remove <branch> <path>' --all --act \
  </dev/null >/dev/null 2>&1
assert_present_path "$SANDBOX/remove-was-called" "the project's remove command ran"
assert_has "$(cat "$SANDBOX/remove-was-called" 2>/dev/null || echo)" \
  "alpha $MAIN/.claude/worktrees/alpha" "and was handed the branch and path it named"
assert_missing_path "$MAIN/.claude/worktrees/alpha" "the worktree is gone"
end_sandbox

# The documented example declares one argument, and a recipe written to it
# rejects a second — so the declared line has to be the call, not a prefix.
new_sandbox "AC7 a command written to the documented example receives its one argument"
add_worktree alpha
push_branch alpha
pr_fixture "$(tip alpha)" 11 closed '"2024-01-01T00:00:00Z"'
cat > "$SANDBOX/bin/project-remove" <<GH
#!/usr/bin/env bash
[ \$# -eq 1 ] || { echo "expected 1 argument, got \$#" >&2; exit 1; }
echo "\$@" > "$SANDBOX/remove-was-called"
git -C "$MAIN" worktree remove --force "$MAIN/.claude/worktrees/\$1"
GH
chmod +x "$SANDBOX/bin/project-remove"
out="$("$SCRIPT" --repo "$MAIN" --remove-cmd 'project-remove <branch>' --all --act </dev/null 2>&1)"
assert_has "$(cat "$SANDBOX/remove-was-called" 2>/dev/null || echo)" "alpha" \
  "the command ran with the branch alone"
assert_has "$out" "removed	$MAIN/.claude/worktrees/alpha" "and the worktree is reclaimed"
assert_branch_gone alpha "and its accounted branch is deleted"
end_sandbox

new_sandbox "AC7 a remove command with no placeholder is handed the branch"
add_worktree alpha
push_branch alpha
pr_fixture "$(tip alpha)" 11 closed '"2024-01-01T00:00:00Z"'
cat > "$SANDBOX/bin/project-remove" <<GH
#!/usr/bin/env bash
echo "\$#:\$@" > "$SANDBOX/remove-was-called"
git -C "$MAIN" worktree remove --force "$MAIN/.claude/worktrees/\$1"
GH
chmod +x "$SANDBOX/bin/project-remove"
"$SCRIPT" --repo "$MAIN" --remove-cmd project-remove --all --act </dev/null >/dev/null 2>&1
assert_has "$(cat "$SANDBOX/remove-was-called" 2>/dev/null || echo)" "1:alpha" \
  "the branch is its one argument"
assert_missing_path "$MAIN/.claude/worktrees/alpha" "the worktree is gone"
end_sandbox

# A project's teardown refuses for a reason the kit cannot see — unapplied
# migrations on a shared database, a process still running. Sweeping the path
# anyway overrides that check and discards why it refused.
new_sandbox "AC7 a remove command that refuses is honoured"
add_worktree alpha
push_branch alpha
pr_fixture "$(tip alpha)" 11 closed '"2024-01-01T00:00:00Z"'
cat > "$SANDBOX/bin/project-remove" <<'GH'
#!/usr/bin/env bash
echo "rolling back alpha"
echo "refusing: migrations still applied on the shared database" >&2
exit 3
GH
chmod +x "$SANDBOX/bin/project-remove"
out="$("$SCRIPT" --repo "$MAIN" --remove-cmd 'project-remove <branch>' --all --act </dev/null 2>&1)"
assert_present_path "$MAIN/.claude/worktrees/alpha/file.txt" "the worktree is left in place"
assert_branch_kept alpha "and its branch is kept"
assert_has "$out" "held	$MAIN/.claude/worktrees/alpha	remove command exited 3" \
  "and it is reported held with the exit status"
assert_has "$out" "refusing: migrations still applied on the shared database" \
  "with the command's own error output"
assert_lacks "$out" "removed	" "and nothing reports it removed"
end_sandbox

# A teardown that unregisters the worktree and then refuses leaves a directory
# git no longer names — exactly what the husk sweep looks for.
new_sandbox "AC7 a refusal is not swept as a husk in the same run"
add_worktree alpha
push_branch alpha
pr_fixture "$(tip alpha)" 11 closed '"2024-01-01T00:00:00Z"'
cat > "$SANDBOX/bin/project-remove" <<GH
#!/usr/bin/env bash
git -C "$MAIN" worktree remove --force "\$2"
mkdir -p "\$2" && echo kept > "\$2/rollback.log"
echo "rollback failed" >&2
exit 1
GH
chmod +x "$SANDBOX/bin/project-remove"
out="$("$SCRIPT" --repo "$MAIN" --remove-cmd 'project-remove <branch> <path>' \
  --worktree-root "$MAIN/.claude/worktrees" --all --act </dev/null 2>&1)"
assert_present_path "$MAIN/.claude/worktrees/alpha/rollback.log" \
  "the refused directory survives the husk sweep"
assert_lacks "$out" "swept	" "and nothing reports it swept"
assert_branch_kept alpha "and its branch is kept"
end_sandbox

new_sandbox "AC7 a quoted argument in the declaration stays one argument"
add_worktree alpha
push_branch alpha
pr_fixture "$(tip alpha)" 11 closed '"2024-01-01T00:00:00Z"'
cat > "$SANDBOX/bin/project-remove" <<GH
#!/usr/bin/env bash
printf '%s|' "\$@" > "$SANDBOX/remove-was-called"
git -C "$MAIN" worktree remove --force "\$3"
GH
chmod +x "$SANDBOX/bin/project-remove"
"$SCRIPT" --repo "$MAIN" --remove-cmd \
  'project-remove --reason "finished work" "<path>"' --all --act </dev/null >/dev/null 2>&1
assert_has "$(cat "$SANDBOX/remove-was-called" 2>/dev/null || echo)" \
  "--reason|finished work|$MAIN/.claude/worktrees/alpha|" \
  "quotes group an argument and are not passed through"
assert_missing_path "$MAIN/.claude/worktrees/alpha" "the worktree is gone"
end_sandbox

# ========================================================================
# AC2/AC3 · The same test, run on its own.
# ========================================================================

new_sandbox "the accounting test on its own"
add_worktree alpha
received="$(tip alpha)"
pr_fixture "$received" 11 closed '"2024-01-01T00:00:00Z"'
if "$SCRIPT" --repo "$MAIN" --account alpha >/dev/null 2>&1
then ok "--account exits 0 when GitHub has the tip"
else bad "--account exits 0 when GitHub has the tip"; fi

echo more > "$MAIN/.claude/worktrees/alpha/extra.txt"
git -C "$MAIN/.claude/worktrees/alpha" add -A
git -C "$MAIN/.claude/worktrees/alpha" commit -qm "never pushed"
out="$("$SCRIPT" --repo "$MAIN" --account alpha 2>&1)"
if [ $? -eq 0 ]
then bad "--account exits non-zero once the tip moves past the PR"
else ok "--account exits non-zero once the tip moves past the PR"; fi
assert_has "$out" "unaccounted	alpha" "and says so on stdout"
end_sandbox

# ========================================================================
# Nothing sweeps on its own: every run names a target or --all.
# ========================================================================

new_sandbox "a run that names no reach is a usage error"
add_worktree alpha
push_branch alpha
pr_fixture "$(tip alpha)" 11 closed '"2024-01-01T00:00:00Z"'
out="$("$SCRIPT" --repo "$MAIN" --worktree-root "$MAIN/.claude/worktrees" --act </dev/null 2>&1)"; status=$?
assert_eq "$status" "2" "neither --target nor --all exits 2"
assert_has "$out" "usage:" "and says how to call it"
assert_present_path "$MAIN/.claude/worktrees/alpha" "and reclaims nothing"
assert_branch_kept alpha "nor deletes a branch"
end_sandbox

# --- summary ------------------------------------------------------------

echo
echo "worktree-reclaim: $passed passed, $failed failed"
[ "$failed" -eq 0 ] || exit 1

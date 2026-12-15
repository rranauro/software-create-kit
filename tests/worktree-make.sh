#!/usr/bin/env bash
set -uo pipefail

# worktree-make's wiring, asserted against throwaway repositories built from
# scratch, with HOME pointed at the sandbox so the runner's own
# ~/.claude/settings.json never wires a case. The trap guarded here is a
# worktree that looks ready and is not: each case checks that the declared
# wiring landed, or that the record says it did not.

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SCRIPT="$ROOT/plugins/build/agent-scripts/worktree-make.sh"
ORIG_PATH="$PATH"
ORIG_HOME="$HOME"

passed=0
failed=0
current=""

ok()  { echo "  ok   $current — $1"; passed=$((passed + 1)); }
bad() { echo "  FAIL $current — $1" >&2; failed=$((failed + 1)); }

assert_eq() { # actual expected label
  if [ "$1" = "$2" ]; then ok "$3"
  else bad "$3"; printf '       read: %s\n       expected: %s\n' "$1" "$2" >&2; fi
}

assert_has() { # haystack needle label
  case "$1" in
    *"$2"*) ok "$3" ;;
    *) bad "$3"; printf '       expected to find: %s\n       in: %s\n' "$2" "$1" >&2 ;;
  esac
}

assert_file() { # path label
  if [ -f "$1" ]; then ok "$2"; else bad "$2"; printf '       missing: %s\n' "$1" >&2; fi
}

assert_no_path() { # path label
  if [ -e "$1" ] || [ -L "$1" ]; then bad "$2"; printf '       present: %s\n' "$1" >&2; else ok "$2"; fi
}

assert_link() { # path target label
  if [ -L "$1" ] && [ "$(readlink "$1")" = "$2" ]; then ok "$3"
  else bad "$3"; printf '       %s is not a link to %s\n' "$1" "$2" >&2; fi
}

# A repository with tracked files, an ignored `.env`, `secret.key`,
# `notes.txt` and `node_modules/`, and an untracked `scratch.txt` nothing
# ignores — so a case can tell "matched and ignored" from either half alone.
# No managed settings are read unless a case names one.
new_sandbox() {
  current="$1"
  echo "==> $current"
  # -P: mktemp hands back /var/... on macOS while git reports /private/var/...
  SANDBOX="$(cd "$(mktemp -d)" && pwd -P)"
  MAIN="$SANDBOX/main"
  export HOME="$SANDBOX/home"
  export WORKTREE_MAKE_MANAGED=""
  mkdir -p "$HOME" "$MAIN"
  git -C "$MAIN" init -q
  git -C "$MAIN" config user.email test@example.com
  git -C "$MAIN" config user.name "Test"
  printf '.env\nsecret.key\nnotes.txt\nnode_modules/\n.claude/worktrees/\n' > "$MAIN/.gitignore"
  echo tracked > "$MAIN/config.yml"
  echo hello > "$MAIN/README.md"
  git -C "$MAIN" add -A
  git -C "$MAIN" commit -qm initial
  echo env > "$MAIN/.env"
  echo key > "$MAIN/secret.key"
  echo notes > "$MAIN/notes.txt"
  echo scratch > "$MAIN/scratch.txt"
  mkdir -p "$MAIN/node_modules/pkg" && echo m > "$MAIN/node_modules/pkg/index.js"
}

end_sandbox() {
  PATH="$ORIG_PATH"
  HOME="$ORIG_HOME"
  rm -rf "$SANDBOX"
}

settings() { # json -> the main checkout's .claude/settings.json
  mkdir -p "$MAIN/.claude"
  printf '%s\n' "$1" > "$MAIN/.claude/settings.json"
}

run() { # args... -> record on stdout, status in $status
  out="$(cd "${RUN_FROM:-$MAIN}" && "$SCRIPT" "$@" </dev/null 2>/dev/null)"
  status=$?
}

# ========================================================================

new_sandbox "no wiring declared gives a plain worktree"
run --name plain-one
assert_eq "$status" 0 "exits 0"
assert_eq "$out" "plain	$MAIN/.claude/worktrees/plain-one" "prints plain and the path"
assert_file "$MAIN/.claude/worktrees/plain-one/README.md" "holds the tracked files"
assert_no_path "$MAIN/.claude/worktrees/plain-one/.env" "and no ignored one"
end_sandbox

new_sandbox ".worktreeinclude copies files it matches that git ignores"
printf '.env\nsecret.key\nconfig.yml\nscratch.txt\n' > "$MAIN/.worktreeinclude"
echo changed-locally > "$MAIN/config.yml"
run --name inc
wt="$MAIN/.claude/worktrees/inc"
assert_eq "$status" 0 "exits 0"
assert_eq "$out" "wired	$wt" "prints wired and the path"
assert_file "$wt/.env" "copies a matched ignored file"
assert_file "$wt/secret.key" "copies each one"
assert_no_path "$wt/notes.txt" "leaves an ignored file it does not match"
assert_no_path "$wt/scratch.txt" "leaves a matched file git does not ignore"
assert_eq "$(cat "$wt/config.yml")" "tracked" "leaves a matched tracked file as git checked it out"
end_sandbox

new_sandbox "worktree.symlinkDirectories links the main checkout's directory"
settings '{"worktree":{"symlinkDirectories":["node_modules"]}}'
run --name links
wt="$MAIN/.claude/worktrees/links"
assert_eq "$out" "wired	$wt" "prints wired and the path"
assert_link "$wt/node_modules" "$MAIN/node_modules" "links node_modules"
end_sandbox

new_sandbox "a symlink directory the main checkout lacks is unwired"
settings '{"worktree":{"symlinkDirectories":["vendor/bundle"]}}'
run --name missing
assert_eq "$status" 3 "exits 3"
assert_has "$out" "unwired	$MAIN/.claude/worktrees/missing	" "prints unwired with the path"
assert_has "$out" "vendor/bundle" "and names the directory"
end_sandbox

new_sandbox "the user's settings are read too"
mkdir -p "$HOME/.claude"
echo '{"worktree":{"symlinkDirectories":["node_modules"]}}' > "$HOME/.claude/settings.json"
run --name user
assert_link "$MAIN/.claude/worktrees/user/node_modules" "$MAIN/node_modules" "links from ~/.claude/settings.json"
end_sandbox

new_sandbox "a WorktreeCreate hook makes the worktree in place of git"
printf '.env\n' > "$MAIN/.worktreeinclude"
cat > "$SANDBOX/hook.sh" <<'HOOK'
#!/usr/bin/env bash
cat > "$SANDBOX_DIR/hook-input.json"
pwd > "$SANDBOX_DIR/hook-cwd"
name="$(jq -r .name "$SANDBOX_DIR/hook-input.json")"
git worktree add -q --detach "$SANDBOX_DIR/elsewhere/$name" >&2
printf 'setting up\n\033[32m%s\033[0m\n\n' "$SANDBOX_DIR/elsewhere/$name"
HOOK
chmod +x "$SANDBOX/hook.sh"
export SANDBOX_DIR="$SANDBOX"
settings '{"hooks":{"WorktreeCreate":[{"hooks":[{"type":"command","command":"\"$SANDBOX_DIR/hook.sh\""}]}]}}'
run --name hooked --session-id abc --transcript /t.jsonl
assert_eq "$status" 0 "exits 0"
assert_eq "$out" "wired	$SANDBOX/elsewhere/hooked" "prints the path the hook printed"
assert_eq "$(jq -r '[.name, .session_id, .transcript_path, .hook_event_name, .cwd] | join(" ")' "$SANDBOX/hook-input.json")" \
  "hooked abc /t.jsonl WorktreeCreate $MAIN" "hands the hook Claude Code's input on stdin"
assert_eq "$(cat "$SANDBOX/hook-cwd")" "$MAIN" "runs the hook from the main checkout"
assert_no_path "$SANDBOX/elsewhere/hooked/.env" "does not apply .worktreeinclude under a hook"
assert_no_path "$MAIN/.claude/worktrees/hooked" "and makes no git worktree of its own"
end_sandbox

new_sandbox "a hook that exits non-zero makes no worktree"
settings '{"hooks":{"WorktreeCreate":[{"hooks":[{"type":"command","command":"echo nope; exit 7"}]}]}}'
run --name broken
assert_eq "$status" 4 "exits 4"
assert_has "$out" "failed	" "prints failed"
assert_has "$out" "exited 7" "with the hook's exit"
assert_no_path "$MAIN/.claude/worktrees/broken" "and no worktree"
end_sandbox

new_sandbox "a hook that prints no path makes no worktree"
settings '{"hooks":{"WorktreeCreate":[{"hooks":[{"type":"command","command":"true"}]}]}}'
run --name silent
assert_eq "$status" 4 "exits 4"
assert_has "$out" "printed no path" "says why"
end_sandbox

new_sandbox "a hook only Claude Code can run is unwired"
settings '{"hooks":{"WorktreeCreate":[{"hooks":[{"type":"http","url":"http://example.test"}]}]}}'
run --name http
assert_eq "$status" 3 "exits 3"
assert_has "$out" "unwired	$MAIN/.claude/worktrees/http	" "prints unwired with the path"
assert_has "$out" "type http" "and names the hook's type"
end_sandbox

new_sandbox "run from inside another worktree, it lands under the main checkout"
run --name first
RUN_FROM="$MAIN/.claude/worktrees/first" run --name second
assert_eq "$out" "plain	$MAIN/.claude/worktrees/second" "prints the main checkout's path"
assert_no_path "$MAIN/.claude/worktrees/first/.claude/worktrees/second" "and does not nest"
end_sandbox

new_sandbox "a name already taken makes no worktree"
run --name taken
run --name taken
assert_eq "$status" 4 "exits 4"
assert_has "$out" "already exists" "says why"
end_sandbox

new_sandbox "settings with no jq to read them is unwired, not plain"
settings '{"worktree":{"symlinkDirectories":["node_modules"]}}'
# A PATH holding every tool the script calls but jq. Each is resolved where the
# runner keeps it, so the case works wherever the suite runs, and one missing
# fails the case by name rather than passing it for the wrong reason.
mkdir -p "$SANDBOX/bin"
stubbed=1
for tool in bash git sed awk tr grep find cp mkdir ln dirname; do
  where="$(command -v "$tool")"
  case "$where" in
    /*) ln -s "$where" "$SANDBOX/bin/$tool" ;;
    *) bad "no $tool on this runner's PATH to stub"; stubbed="" ;;
  esac
done
if [ -n "$stubbed" ]; then
  PATH="$SANDBOX/bin" run --name nojq
  assert_eq "$status" 3 "exits 3"
  assert_has "$out" "unwired	$MAIN/.claude/worktrees/nojq	" "prints unwired with the path"
  assert_has "$out" "jq is not installed" "and says jq is missing"
fi
end_sandbox

new_sandbox "a managed-policy hook is reported, not run"
mkdir -p "$SANDBOX/managed"
echo '{"hooks":{"WorktreeCreate":[{"hooks":[{"type":"command","command":"touch \"$SANDBOX_DIR/ran\"; exit 1"}]}]}}' \
  > "$SANDBOX/managed/managed-settings.json"
export SANDBOX_DIR="$SANDBOX"
printf '.env\n' > "$MAIN/.worktreeinclude"
WORKTREE_MAKE_MANAGED="$SANDBOX/nowhere.json:$SANDBOX/managed/managed-settings.json" run --name managed
assert_eq "$status" 3 "exits 3"
assert_has "$out" "unwired	$MAIN/.claude/worktrees/managed	" "prints unwired with the path"
assert_has "$out" "$SANDBOX/managed/managed-settings.json" "and names the managed file"
assert_no_path "$SANDBOX/ran" "never runs the hook"
assert_no_path "$MAIN/.claude/worktrees/managed/.env" "nor applies what the hook would have replaced"
end_sandbox

new_sandbox "a plugin's hook is reported, not run"
mkdir -p "$HOME/.claude/plugins/cache/some/plugin/hooks"
echo '{"hooks":{"WorktreeCreate":[{"hooks":[{"type":"command","command":"exit 1"}]}]}}' \
  > "$HOME/.claude/plugins/cache/some/plugin/hooks/hooks.json"
run --name plugged
assert_eq "$status" 3 "exits 3"
assert_has "$out" "plugin/hooks/hooks.json" "and names the plugin's hooks file"
end_sandbox

new_sandbox "disableAllHooks runs no hook"
mkdir -p "$HOME/.claude/plugins/p/hooks"
echo '{"hooks":{"WorktreeCreate":[]}}' > "$HOME/.claude/plugins/p/hooks/hooks.json"
settings '{"disableAllHooks":true,"worktree":{"symlinkDirectories":["node_modules"]},"hooks":{"WorktreeCreate":[{"hooks":[{"type":"command","command":"exit 9"}]}]}}'
run --name nohooks
assert_eq "$status" 0 "exits 0"
assert_eq "$out" "wired	$MAIN/.claude/worktrees/nohooks" "makes it with git, ignoring the plugin's hook too"
assert_link "$MAIN/.claude/worktrees/nohooks/node_modules" "$MAIN/node_modules" "and applies the declarations"
end_sandbox

new_sandbox "a linked directory .worktreeinclude also matches is linked, not copied"
settings '{"worktree":{"symlinkDirectories":["node_modules"]}}'
printf 'node_modules/\n.env\n' > "$MAIN/.worktreeinclude"
run --name overlap
wt="$MAIN/.claude/worktrees/overlap"
assert_eq "$status" 0 "exits 0"
assert_eq "$out" "wired	$wt" "prints wired"
assert_link "$wt/node_modules" "$MAIN/node_modules" "links the directory"
assert_file "$wt/.env" "and still copies the rest"
end_sandbox

new_sandbox "a call without --name is a usage error"
run
assert_eq "$status" 2 "exits 2"
assert_eq "$out" "" "prints no record"
end_sandbox

# --- summary ------------------------------------------------------------

echo
echo "worktree-make: $passed passed, $failed failed"
[ "$failed" -eq 0 ] || exit 1

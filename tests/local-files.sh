#!/usr/bin/env bash
set -uo pipefail

# Making a gitignored local location ready, asserted against a scratch
# repository with a worktree of its own. The trap is where the exclude lands —
# the common git directory, so every worktree reads it, and never a tracked
# .gitignore.

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SCRIPT="${LOCAL_FILES_SCRIPT:-$ROOT/plugins/core/agent-scripts/local-files.sh}"

passed=0
failed=0
current=""

ok()  { echo "  ok   $current — $1"; passed=$((passed + 1)); }
bad() { echo "  FAIL $current — $1" >&2; failed=$((failed + 1)); }

assert_eq() { # actual expected label
  if [ "$1" = "$2" ]; then ok "$3"
  else bad "$3"; diff <(printf '%s\n' "$2") <(printf '%s\n' "$1") | sed 's/^/       /' >&2; fi
}

assert_has() { # haystack needle label
  case "$1" in
    *"$2"*) ok "$3" ;;
    *)      bad "$3"; printf '       expected to find: %s\n' "$2" >&2 ;;
  esac
}

check() { # label command...
  local label="$1"; shift
  if "$@"; then ok "$label"; else bad "$label"; fi
}

# Runs the script from the worktree, the way a pass would; sets code, stdout and
# stderr.
run() {
  stdout="$SANDBOX/stdout" stderr="$SANDBOX/stderr"
  (cd "$WT" && "$SCRIPT" "$@") > "$stdout" 2> "$stderr"; code=$?
}

new_sandbox() {
  current="$1"
  echo "==> $current"
  SANDBOX="$(cd "$(mktemp -d)" && pwd -P)"
  MAIN="$SANDBOX/repo"
  WT="$MAIN/.claude/worktrees/1-x"
  git init -q -b main "$MAIN"
  git -C "$MAIN" config user.name test
  git -C "$MAIN" config user.email test@example.com
  git -C "$MAIN" config commit.gpgsign false
  printf '.claude/worktrees/\n' > "$MAIN/.gitignore"
  git -C "$MAIN" add -A
  git -C "$MAIN" commit -q -m init
  git -C "$MAIN" worktree add -q -b 1-x "$WT"
  EXCLUDE="$MAIN/.git/info/exclude"
}

exclude_lines() { grep -c "$1" "$EXCLUDE" 2>/dev/null || true; }

new_sandbox "a relative location inside the repository is made and excluded"
run ready "$MAIN" tmp
assert_eq "$code" "0" "exits 0"
check "the directory exists in the main checkout" test -d "$MAIN/tmp"
assert_eq "$(exclude_lines '^/tmp$')" "1" "the common exclude names it from the root"
check "git ignores it in the main checkout" git -C "$MAIN" check-ignore -q tmp
mkdir -p "$WT/tmp"
check "git ignores it in a worktree too" git -C "$WT" check-ignore -q tmp
assert_eq "$(git -C "$MAIN" status --porcelain)" "" "the main checkout is still clean"
assert_eq "$(cat "$MAIN/.gitignore")" ".claude/worktrees/" "the tracked .gitignore is untouched"

new_sandbox "a location that is itself a link into a cache is still excluded"
mkdir -p "$SANDBOX/cache"
ln -s "$SANDBOX/cache" "$MAIN/tmp"
run ready "$MAIN" tmp
assert_eq "$code" "0" "exits 0"
assert_eq "$(exclude_lines '^/tmp$')" "1" "the repository entry is excluded, not its target"
assert_eq "$(git -C "$MAIN" status --porcelain)" "" "the link is not left to be staged"

new_sandbox "an absolute location inside the repository is excluded by its relative path"
run ready "$MAIN" "$MAIN/notes/kit"
assert_eq "$code" "0" "exits 0"
check "the directory exists" test -d "$MAIN/notes/kit"
assert_eq "$(exclude_lines '^/notes/kit$')" "1" "excluded from the root"

new_sandbox "a second call adds nothing"
run ready "$MAIN" tmp
run ready "$MAIN" tmp
assert_eq "$code" "0" "exits 0"
assert_eq "$(exclude_lines '^/tmp$')" "1" "one line, not two"

new_sandbox "a location git already ignores is not excluded again"
printf '.claude/worktrees/\ntmp/\n' > "$MAIN/.gitignore"
git -C "$MAIN" commit -q -am "ignore tmp"
run ready "$MAIN" tmp
assert_eq "$code" "0" "exits 0"
check "the directory exists" test -d "$MAIN/tmp"
assert_eq "$(exclude_lines tmp)" "0" "the exclude gains nothing"

new_sandbox "a missing info directory is created"
rm -rf "$MAIN/.git/info"
run ready "$MAIN" tmp
assert_eq "$code" "0" "exits 0"
assert_eq "$(exclude_lines '^/tmp$')" "1" "the exclude is written"

new_sandbox "a location outside the repository is made and left alone"
run ready "$MAIN" "$SANDBOX/elsewhere/tmp"
assert_eq "$code" "0" "exits 0"
check "the directory exists" test -d "$SANDBOX/elsewhere/tmp"
assert_eq "$(exclude_lines elsewhere)" "0" "nothing is excluded"
assert_has "$(cat "$stdout")" "outside" "says it is outside the repository"

new_sandbox "a location with a space reads and excludes cleanly"
run ready "$MAIN" "kit notes"
assert_eq "$code" "0" "exits 0"
check "the directory exists" test -d "$MAIN/kit notes"
check "git ignores it" git -C "$MAIN" check-ignore -q "kit notes"

new_sandbox "wrong arguments are a usage error"
run ready "$MAIN"
assert_eq "$code" "2" "ready with no path exits 2"
run nonsense a b
assert_eq "$code" "2" "an unknown verb exits 2"
run ready "$SANDBOX/not-a-repo" tmp
assert_eq "$code" "1" "a main checkout that is no repository exits 1"
check "and makes nothing there" test ! -e "$SANDBOX/not-a-repo/tmp"

echo
echo "$passed passed, $failed failed"
[ "$failed" -eq 0 ]

#!/usr/bin/env bash
set -uo pipefail

# Which native blockers ticket-blockers.sh names, asserted with `gh` stubbed on
# PATH. The traps are a blocker closed as something other than completed read
# as clear, a blocker on a later page dropped, and a failed lookup read as
# "no blockers".

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SCRIPT="$ROOT/plugins/build/agent-scripts/ticket-blockers.sh"

passed=0
failed=0
ok()  { echo "  ok   $1"; passed=$((passed + 1)); }
bad() { echo "  FAIL $1" >&2; failed=$((failed + 1)); }

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/bin"
cat > "$tmp/bin/gh" <<'SH'
#!/usr/bin/env bash
case "$*" in
  *dependencies/blocked_by*)
    printf '%s\n' "$*" > "$GH_ARGS"
    [ -n "${GH_FAIL:-}" ] && { echo "gh: boom" >&2; exit 1; }
    cat "$GH_PAGES" ;;
  *)
    [ -n "${GH_REPO_FAIL:-}" ] && { echo "gh: boom" >&2; exit 1; }
    echo "acme/kit" ;;
esac
SH
chmod +x "$tmp/bin/gh"
export GH_ARGS="$tmp/args" GH_PAGES="$tmp/pages"

row() { # number state state_reason repo
  printf '{"number": %s, "state": "%s", "state_reason": %s, "repository_url": "https://api.github.com/repos/%s"}' \
    "$1" "$2" "$3" "$4"
}

run() { PATH="$tmp/bin:$PATH" "$SCRIPT" "$@"; }

echo "==> ticket-blockers.sh"

printf '[%s]\n' "$(row 10 open null acme/kit)" > "$tmp/pages"
out="$(run 40)"; code=$?
[ "$code" -eq 0 ] && [ "$out" = "#10 open" ] && ok "names an open blocker" \
  || bad "names an open blocker (exit $code, got '$out')"
case "$(cat "$tmp/args")" in
  *"--paginate"*"issues/40/dependencies/blocked_by"*) ok "pages through the issue's blocked_by list" ;;
  *) bad "pages through the issue's blocked_by list (got: $(cat "$tmp/args"))" ;;
esac

printf '[%s]\n' "$(row 11 closed '"completed"' acme/kit)" > "$tmp/pages"
out="$(run 40)"; code=$?
[ "$code" -eq 0 ] && [ -z "$out" ] && ok "a blocker closed as completed is clear" \
  || bad "a blocker closed as completed is clear (exit $code, got '$out')"

printf '[%s,%s,%s,%s]\n' "$(row 11 closed '"completed"' acme/kit)" \
  "$(row 12 closed '"not_planned"' acme/kit)" "$(row 13 closed '"duplicate"' acme/kit)" \
  "$(row 14 closed null acme/kit)" > "$tmp/pages"
out="$(run 40)"; code=$?
want="$(printf '#12 closed as not planned\n#13 closed as duplicate\n#14 closed as no reason')"
[ "$code" -eq 0 ] && [ "$out" = "$want" ] && ok "names a blocker closed as anything but completed" \
  || bad "names a blocker closed as anything but completed (exit $code, got '$out')"

printf '[%s]\n' "$(row 7 open null other/lib)" > "$tmp/pages"
out="$(run 40)"
[ "$out" = "other/lib#7 open" ] && ok "names a blocker in another repo with its repo" \
  || bad "names a blocker in another repo with its repo (got '$out')"

printf '[%s]\n[%s]\n' "$(row 11 closed '"completed"' acme/kit)" "$(row 15 open null acme/kit)" > "$tmp/pages"
out="$(run 40)"
[ "$out" = "#15 open" ] && ok "reads a blocker on a later page" \
  || bad "reads a blocker on a later page (got '$out')"

printf '[]\n' > "$tmp/pages"
out="$(run '#40')"; code=$?
[ "$code" -eq 0 ] && [ -z "$out" ] && ok "no blockers prints nothing, exit 0" \
  || bad "no blockers prints nothing, exit 0 (exit $code, got '$out')"

out="$(GH_FAIL=1 run 40 2>/dev/null)"; code=$?
[ "$code" -eq 1 ] && [ -z "$out" ] && ok "a failed lookup exits 1 and names nothing" \
  || bad "a failed lookup exits 1 and names nothing (exit $code, got '$out')"

out="$(GH_REPO_FAIL=1 run 40 2>/dev/null)"; code=$?
[ "$code" -eq 1 ] && [ -z "$out" ] && ok "an unresolved repository exits 1 and names nothing" \
  || bad "an unresolved repository exits 1 and names nothing (exit $code, got '$out')"

printf '{"message": "Not Found"}\n' > "$tmp/pages"
out="$(run 40 2>/dev/null)"; code=$?
[ "$code" -eq 1 ] && [ -z "$out" ] && ok "an unreadable answer exits 1 and names nothing" \
  || bad "an unreadable answer exits 1 and names nothing (exit $code, got '$out')"

run 2>/dev/null; code=$?
[ "$code" -eq 2 ] && ok "no issue is a usage error" || bad "no issue is a usage error (exit $code)"

run abc 2>/dev/null; code=$?
[ "$code" -eq 2 ] && ok "a non-number is a usage error" || bad "a non-number is a usage error (exit $code)"

run 1 2 2>/dev/null; code=$?
[ "$code" -eq 2 ] && ok "two issues is a usage error" || bad "two issues is a usage error (exit $code)"

echo
echo "$passed passed, $failed failed"
[ "$failed" -eq 0 ]

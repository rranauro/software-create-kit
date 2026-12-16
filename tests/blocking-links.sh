#!/usr/bin/env bash
set -uo pipefail

# What blocking-links.sh asks GitHub for, asserted with `gh` stubbed on PATH.
# The trap is the endpoint taking a blocker's database id, not its number: the
# stub gives every issue an id unlike its number and records each call. The
# others are a refusal dropped or ending the run, and a link posted twice.

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SCRIPT="$ROOT/plugins/build/agent-scripts/blocking-links.sh"

passed=0
failed=0
ok()  { echo "  ok   $1"; passed=$((passed + 1)); }
bad() { echo "  FAIL $1" >&2; failed=$((failed + 1)); }

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/bin"
# Issue <n> has id 9000<n>. GH_EXISTING lists the issue's linked blockers;
# GH_LIST_FAIL, GH_LOOKUP_FAIL=<n> and GH_POST_FAIL=<id> make that call fail.
cat > "$tmp/bin/gh" <<'SH'
#!/usr/bin/env bash
all="$*"
printf '%s\n' "$all" >> "$GH_CALLS"
case "$all" in
  *"--paginate"*"/dependencies/blocked_by"*)
    [ -n "${GH_LIST_FAIL:-}" ] && { echo "gh: Not Found (HTTP 404)" >&2; exit 1; }
    printf '%s' "${GH_EXISTING:-}" | tr ' ' '\n' | sed '/^$/d' ;;
  *"-X POST"*)
    id="${all##*issue_id=}"
    [ "$id" = "${GH_POST_FAIL:-}" ] && { echo "gh: Validation Failed (HTTP 422)" >&2; exit 1; }
    echo '{}' ;;
  *"--jq .id"*)
    n="${all#*issues/}"; n="${n%% *}"
    [ "$n" = "${GH_LOOKUP_FAIL:-}" ] && { echo "gh: Not Found (HTTP 404)" >&2; exit 1; }
    echo "9000$n" ;;
  *) echo "unexpected: $*" >&2; exit 9 ;;
esac
SH
chmod +x "$tmp/bin/gh"
export GH_CALLS="$tmp/calls"

run() { : > "$GH_CALLS"; PATH="$tmp/bin:$PATH" "$SCRIPT" "$@"; }
posts() { grep -- '-X POST' "$GH_CALLS"; }

echo "==> blocking-links.sh"

out="$(run 30 '#11' 12 2>"$tmp/err")"; code=$?
p="$(posts)"
case "$p" in
  *"issues/30/dependencies/blocked_by -F issue_id=900011"*"issues/30/dependencies/blocked_by -F issue_id=900012"*)
    ok "posts each blocker's id, not its number" ;;
  *) bad "posts each blocker's id, not its number (got: $p)" ;;
esac
[ "$code" -eq 0 ] && [ "$out" = "linked: #30 blocked by #11
linked: #30 blocked by #12" ] && [ ! -s "$tmp/err" ] && ok "every link added exits 0 and says so" \
  || bad "every link added exits 0 and says so (exit $code, got '$out')"

grep -q -- '--paginate.*per_page=' "$GH_CALLS" && ok "reads existing blockers with a page size and --paginate" \
  || bad "reads existing blockers with a page size and --paginate ($(cat "$GH_CALLS"))"

out="$(GH_EXISTING="11 40" run 30 11 12)"; code=$?
p="$(posts)"
[ "$code" -eq 0 ] && ! grep -q "issues/11 " "$GH_CALLS" && [ "$(printf '%s\n' "$p" | grep -c .)" -eq 1 ] \
  && case "$out" in "already linked: #30 blocked by #11"*"linked: #30 blocked by #12") true ;; *) false ;; esac \
  && ok "an already-linked blocker is not posted again" \
  || bad "an already-linked blocker is not posted again (exit $code, out '$out', posts: $p)"

run 30 11 11 >/dev/null
[ "$(posts | grep -c .)" -eq 1 ] && ok "a blocker named twice is posted once" \
  || bad "a blocker named twice is posted once ($(posts))"

out="$(GH_POST_FAIL=900011 run 30 11 12 2>"$tmp/err")"; code=$?
err="$(cat "$tmp/err")"
[ "$code" -eq 1 ] && case "$err" in "refused: #30 blocked by #11: gh: Validation Failed (HTTP 422)") true ;; *) false ;; esac \
  && ok "a refused link names both issues on stderr and exits 1" \
  || bad "a refused link names both issues on stderr and exits 1 (exit $code, err '$err')"
[ "$out" = "linked: #30 blocked by #12" ] && ok "the next blocker is still linked after a refusal" \
  || bad "the next blocker is still linked after a refusal (got '$out')"

out="$(GH_LOOKUP_FAIL=11 run 30 11 12 2>"$tmp/err")"; code=$?
err="$(cat "$tmp/err")"
[ "$code" -eq 1 ] && case "$err" in "refused: #30 blocked by #11: could not look up #11"*) true ;; *) false ;; esac \
  && [ "$out" = "linked: #30 blocked by #12" ] && ok "a blocker that cannot be looked up is refused, the rest still tried" \
  || bad "a blocker that cannot be looked up is refused, the rest still tried (exit $code, err '$err', out '$out')"

out="$(GH_LIST_FAIL=1 run 30 11 12 2>"$tmp/err")"; code=$?
[ "$code" -eq 1 ] && [ -z "$out" ] && [ -z "$(posts)" ] \
  && grep -q "^refused: #30 blocked by #11: " "$tmp/err" && grep -q "^refused: #30 blocked by #12: " "$tmp/err" \
  && ok "unreadable existing blockers refuses every link, posting none" \
  || bad "unreadable existing blockers refuses every link, posting none (exit $code, err '$(cat "$tmp/err")')"

for args in "30" "" "30 x" "abc 11"; do
  # shellcheck disable=SC2086
  run $args >/dev/null 2>&1; code=$?
  [ "$code" -eq 2 ] && [ ! -s "$GH_CALLS" ] && ok "usage error for '$args' exits 2 without calling gh" \
    || bad "usage error for '$args' exits 2 without calling gh (exit $code)"
done

echo
echo "$passed passed, $failed failed"
[ "$failed" -eq 0 ]

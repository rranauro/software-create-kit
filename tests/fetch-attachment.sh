#!/usr/bin/env bash
set -uo pipefail

# Downloading a PR body attachment, asserted with `gh` and `curl` stubbed on
# PATH. The traps are the token: it must reach GitHub's attachment host and no
# other, and never appear on a command line, in the output or in an error.

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SCRIPT="${FETCH_ATTACHMENT_SCRIPT:-$ROOT/plugins/review/agent-scripts/fetch-attachment.sh}"
ORIG_PATH="$PATH"
TOKEN="gho_secret123"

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

assert_lacks() { # haystack needle label
  case "$1" in
    *"$2"*) bad "$3"; printf '       did not expect: %s\n' "$2" >&2 ;;
    *)      ok "$3" ;;
  esac
}

check() { # label command...
  local label="$1"; shift
  if "$@"; then ok "$label"; else bad "$label"; fi
}

run() {
  stdout="$SANDBOX/stdout" stderr="$SANDBOX/stderr"
  "$SCRIPT" "$@" > "$stdout" 2> "$stderr"; code=$?
}

# The curl stub records its arguments and the headers it read from stdin, and
# writes the body to -o unless CURL_FAIL is set, as `curl -f` does on an HTTP
# error.
new_sandbox() {
  current="$1"
  echo "==> $current"
  SANDBOX="$(cd "$(mktemp -d)" && pwd -P)"
  mkdir -p "$SANDBOX/bin"
  export ARGS="$SANDBOX/curl-args" HEADERS="$SANDBOX/curl-headers" GH_CALLS="$SANDBOX/gh-calls"
  export TOKEN CURL_FAIL="" GH_FAIL=""
  : > "$GH_CALLS"

  cat > "$SANDBOX/bin/gh" <<'GH'
#!/usr/bin/env bash
printf '%s\n' "$*" >> "$GH_CALLS"
[ "$1 $2" = "auth token" ] || exit 1
[ -z "$GH_FAIL" ] || { echo "not logged in" >&2; exit 1; }
printf '%s\n' "$TOKEN"
GH
  cat > "$SANDBOX/bin/curl" <<'CURL'
#!/usr/bin/env bash
printf '%s\n' "$@" > "$ARGS"
out=""
while [ $# -gt 0 ]; do
  case "$1" in
    -o) out="$2"; shift ;;
    -H) [ "$2" = "@-" ] && cat > "$HEADERS"; shift ;;
  esac
  shift
done
[ -z "$CURL_FAIL" ] || { echo "curl: (22) The requested URL returned error: 404" >&2; exit 22; }
printf 'jpeg' > "$out"
CURL
  chmod +x "$SANDBOX/bin/gh" "$SANDBOX/bin/curl"
  export PATH="$SANDBOX/bin:$ORIG_PATH"
}

URL="https://github.com/user-attachments/assets/0b1c-shot"

new_sandbox "an attachment is downloaded with the token in a header"
run "$URL" "$SANDBOX/shot1.jpg"
assert_eq "$code" "0" "exits 0"
assert_eq "$(cat "$SANDBOX/shot1.jpg")" "jpeg" "the file is written where asked"
assert_eq "$(cat "$HEADERS")" "Authorization: token $TOKEN" "the token travels as a header"
assert_has "$(cat "$ARGS")" "$URL" "curl fetches the url"
assert_lacks "$(cat "$ARGS")" "$TOKEN" "the token is never a curl argument"
assert_lacks "$(cat "$stdout" "$stderr")" "$TOKEN" "the token is never printed"

new_sandbox "a url off GitHub's attachment host never gets the token"
for url in "https://example.com/user-attachments/assets/x" \
           "http://github.com/user-attachments/assets/x" \
           "https://github.com.evil.test/user-attachments/assets/x" \
           "https://github.com/owner/repo/raw/main/x.png" \
           "https://github.com/user-attachments/../owner/repo/x.png"; do
  run "$url" "$SANDBOX/shot.jpg"
  assert_eq "$code" "2" "refuses $url"
done
assert_eq "$(cat "$GH_CALLS")" "" "the token was never asked for"
check "curl never ran" test ! -e "$ARGS"
check "no file was written" test ! -e "$SANDBOX/shot.jpg"

new_sandbox "a failed download exits 1 and leaves no file"
CURL_FAIL=1
run "$URL" "$SANDBOX/shot1.jpg"
assert_eq "$code" "1" "exits 1"
check "no file is left" test ! -e "$SANDBOX/shot1.jpg"
assert_has "$(cat "$stderr")" "$URL" "names the url"
assert_lacks "$(cat "$stdout" "$stderr")" "$TOKEN" "the token is never printed"

new_sandbox "no token exits 1 without fetching"
GH_FAIL=1
run "$URL" "$SANDBOX/shot1.jpg"
assert_eq "$code" "1" "exits 1"
check "curl never ran" test ! -e "$ARGS"

new_sandbox "wrong arguments are a usage error"
run "$URL"
assert_eq "$code" "2" "exits 2 with no out path"

echo
echo "$passed passed, $failed failed"
[ "$failed" -eq 0 ]

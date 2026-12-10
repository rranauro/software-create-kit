#!/usr/bin/env bash
set -uo pipefail

# Downloads one image attached to a pull request body — a
# https://github.com/user-attachments/ URL — to <out>, so a reviewer can look
# at it.
#
# A script because the download needs the gh token, and in a prompt that means
# a command nested in another, which no simple allow rule matches, plus a curl
# a session's rules rarely allow. It also keeps the token where a
# prompt cannot leak it: fetched here, handed to curl on stdin rather than as an
# argument, and sent only to GitHub's attachment host. A body is written by
# whoever opened the PR, so a URL anywhere else is refused before the token is
# read. `tests/fetch-attachment.sh` holds it to that.

if [ $# -ne 2 ]; then
  echo "usage: fetch-attachment.sh <https://github.com/user-attachments/...> <out>" >&2
  exit 2
fi
url="$1" out="$2"

case "$url" in
  # A dot-dot segment would walk the path out of the attachment prefix.
  */../*|*/..|*[[:space:]]*)
    echo "fetch-attachment: refusing $url — not a plain attachment URL" >&2
    exit 2
    ;;
  https://github.com/user-attachments/*) ;;
  *)
    echo "fetch-attachment: refusing $url — only https://github.com/user-attachments/ URLs are fetched" >&2
    exit 2
    ;;
esac

token="$(gh auth token 2>/dev/null)" && [ -n "$token" ] || {
  echo "fetch-attachment: gh has no token; run gh auth login" >&2
  exit 1
}

# curl drops the header when a redirect leaves github.com, which is where the
# signed storage URL it lands on wants none.
if ! printf 'Authorization: token %s\n' "$token" |
    curl -fsSL -H @- -o "$out" "$url" 2>/dev/null; then
  rm -f "$out"
  echo "fetch-attachment: could not download $url" >&2
  exit 1
fi
echo "fetched: $out"

#!/usr/bin/env bash
set -uo pipefail

# Makes a gitignored local location ready to write — the step
# `core:working-files` gives a pass for each of its local locations.
#
# A script because the step needs what a session's allow rules do not match: a
# directory created, a line appended to a file, and a command nested in another
# to find where that file is. Written out in a prompt they stall a run with
# nobody to answer a permission prompt; here they are one allowable
# call. `tests/local-files.sh` holds the behaviour.
#
#   ready <main checkout> <path>
#     Creates <path> (absolute, or relative to the main checkout). Inside the
#     repository and not already ignored, it is added to the exclude of the main
#     checkout's git directory — the common one every worktree reads — never to
#     a tracked .gitignore, which would be a change no ticket owns.

usage() {
  echo "usage: local-files.sh ready <main checkout> <path>" >&2
  exit 2
}

[ $# -eq 3 ] || usage

case "$1" in
  ready)
    main="$2" path="$3"
    gitdir="$(git -C "$main" rev-parse --absolute-git-dir 2>/dev/null)" || {
      echo "local-files: $main is not a git checkout" >&2
      exit 1
    }
    top="$(git -C "$main" rev-parse --show-toplevel)"
    case "$path" in
      /*) abs="$path" ;;
      *)  abs="$top/$path" ;;
    esac
    mkdir -p "$abs" || exit 1
    # Compared physically, so a checkout reached through a link still knows its
    # own paths — the parent only: a location that is itself a link into a
    # cache is still an entry of the repository, and the one to exclude.
    abs="${abs%/}"
    abs="$(cd "$(dirname "$abs")" && pwd -P)/$(basename "$abs")"
    top="$(cd "$top" && pwd -P)"
    case "$abs/" in
      "$top"/*/) rel="${abs#"$top"/}" ;;
      *) echo "ready: $abs (outside the repository; nothing to exclude)"; exit 0 ;;
    esac
    if git -C "$top" check-ignore -q -- "$rel"; then
      echo "ready: $abs (already ignored)"
      exit 0
    fi
    mkdir -p "$gitdir/info" || exit 1
    # An exclude whose last line has no newline would swallow ours into it.
    if [ -s "$gitdir/info/exclude" ] && [ -n "$(tail -c 1 "$gitdir/info/exclude")" ]; then
      printf '\n' >> "$gitdir/info/exclude"
    fi
    printf '/%s\n' "$rel" >> "$gitdir/info/exclude" || exit 1
    echo "ready: $abs (excluded as /$rel)"
    ;;
  *) usage ;;
esac

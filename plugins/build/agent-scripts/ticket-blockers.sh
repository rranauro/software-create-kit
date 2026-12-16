#!/usr/bin/env bash
set -uo pipefail

# Names each native GitHub blocker of an issue that has not closed as
# completed, or nothing. A run started on a ticket stops on any it names before
# it makes a worktree: a sibling slice that has not merged is a blocker a merge
# will close, so no person's label marks it, and building over it either
# duplicates the sibling or finds its code missing. Closed as anything but
# completed — not planned, a duplicate, no reason — did not deliver what the
# ticket waits on, so it still blocks. The native link, not the prose "Blocked
# by" section: the link is what a person removes to say the ticket no longer
# waits.
#
#   ticket-blockers.sh <issue>
#
# Prints one line per such blocker — `#<n> <state>`, or `<owner>/<repo>#<n>
# <state>` for one in another repository, where <state> is `open` or
# `closed as <reason>` — and exits 0; prints nothing and exits 0 where every
# blocker closed as completed or there is none. Exits 1 when gh fails or its
# answer cannot be read, printing nothing on stdout: a lookup that could not
# run is not an answer, and the caller stops the ticket rather than build it
# over a blocker it could not see. Exits 2 on usage.

usage() {
  echo "usage: ticket-blockers.sh <issue>" >&2
  exit 2
}

[ $# -eq 1 ] || usage
ISSUE="${1#\#}"
case "$ISSUE" in ''|*[!0-9]*) usage ;; esac

repo="$(gh api 'repos/{owner}/{repo}' --jq .full_name)" && [ -n "$repo" ] || {
  echo "ticket-blockers: could not resolve the repository; no answer for #$ISSUE" >&2
  exit 1
}

# --paginate is load-bearing: a blocker on a page past the first would
# otherwise drop silently and read as clear.
pages="$(gh api --paginate \
  "repos/{owner}/{repo}/issues/$ISSUE/dependencies/blocked_by?per_page=100")" || {
  echo "ticket-blockers: gh api failed; no answer for #$ISSUE" >&2
  exit 1
}

printf '%s' "$pages" | python3 -c '
import json, sys
repo = sys.argv[1].lower()
text = sys.stdin.read()
dec = json.JSONDecoder()
rows, i = [], 0
# gh prints each page as its own JSON array, back to back.
while True:
    while i < len(text) and text[i].isspace():
        i += 1
    if i >= len(text):
        break
    page, i = dec.raw_decode(text, i)
    if not isinstance(page, list):
        raise ValueError("not a list of issues")
    rows.extend(page)
out = []
for row in rows:
    state = row["state"]
    reason = row.get("state_reason")
    if state == "closed" and reason == "completed":
        continue
    owner_repo = row["repository_url"].rstrip("/").split("/repos/", 1)[1]
    ref = ("#%d" if owner_repo.lower() == repo else owner_repo + "#%d") % row["number"]
    if state == "open":
        out.append(ref + " open")
    else:
        out.append("%s closed as %s" % (ref, (reason or "no reason").replace("_", " ")))
print("\n".join(out), end="\n" if out else "")
' "$repo" || {
  echo "ticket-blockers: could not read gh's answer for #$ISSUE" >&2
  exit 1
}

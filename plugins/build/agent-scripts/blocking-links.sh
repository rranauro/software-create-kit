#!/usr/bin/env bash
set -uo pipefail

# Gives an issue GitHub's native "blocked by" link to each issue its prose
# "Blocked by" section names. The prose is for people; a link is what a reader
# can take without parsing text in which a bare `#123` turns up all the time.
#
#   blocking-links.sh <issue> <blocker>...
#
# Issue numbers, with or without a leading `#`. The endpoint takes the
# blocker's database id, not its number, so each blocker is looked up first —
# a number sent in its place links some other issue, or none.
#
# It only adds. A set is linked as it is filed, so nothing is there to take
# away, and removing a link a person added by hand is not this script's call.
# A blocker already linked is left as it is.
#
# Prints one line per blocker on stdout: `linked:` or `already linked:`.
# A link GitHub refuses — the lookup or the link itself — prints
# `refused: #<issue> blocked by #<blocker>: <gh's message>` on stderr, and the
# remaining blockers are still tried. Exits 0 when every link is in place, 1
# when any was refused, 2 on a usage error. A refusal is never an answer the
# caller drops: it names both issues so a person can add the link or say why
# not.

usage() {
  echo "usage: blocking-links.sh <issue> <blocker>..." >&2
  exit 2
}

[ $# -ge 2 ] || usage
ISSUE="${1#\#}"
shift
case "$ISSUE" in ''|*[!0-9]*) usage ;; esac
BLOCKERS=()
for b in "$@"; do
  b="${b#\#}"
  case "$b" in ''|*[!0-9]*) usage ;; esac
  case " ${BLOCKERS[*]-} " in *" $b "*) continue ;; esac
  BLOCKERS+=("$b")
done

err="$(mktemp)"
trap 'rm -f "$err"' EXIT
refused=0
refuse() { # blocker, message
  echo "refused: #$ISSUE blocked by #$1: $2" >&2
  refused=1
}
gh_msg() { tr '\n' ' ' < "$err" | sed 's/ *$//'; }

# The explicit page size and --paginate are load-bearing: an issue with more
# blockers than one default page would otherwise read some as missing and post
# them again.
existing="$(gh api --paginate \
  "repos/{owner}/{repo}/issues/$ISSUE/dependencies/blocked_by?per_page=100" \
  --jq '.[].number' 2>"$err")" || {
  msg="could not read #$ISSUE's existing blockers: $(gh_msg)"
  for b in "${BLOCKERS[@]}"; do refuse "$b" "$msg"; done
  exit 1
}

for b in "${BLOCKERS[@]}"; do
  if printf '%s\n' "$existing" | grep -qx "$b"; then
    echo "already linked: #$ISSUE blocked by #$b"
    continue
  fi
  id="$(gh api "repos/{owner}/{repo}/issues/$b" --jq .id 2>"$err")" || {
    refuse "$b" "could not look up #$b: $(gh_msg)"
    continue
  }
  case "$id" in ''|*[!0-9]*) refuse "$b" "no id for #$b (got '$id')"; continue ;; esac
  if gh api -X POST "repos/{owner}/{repo}/issues/$ISSUE/dependencies/blocked_by" \
    -F "issue_id=$id" >/dev/null 2>"$err"; then
    echo "linked: #$ISSUE blocked by #$b"
  else
    refuse "$b" "$(gh_msg)"
  fi
done

exit "$refused"

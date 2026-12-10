# The session that opens a PR runs its review

Partly superseded by [ADR 0025](0025-answering-review-comments-leaves-the-kit.md):
no review round reads the posted comment or waits on its stamp; the format
stays, and a later review reads both. The decision stands.

`/build:new-pull-request` asks, in its own session, for the review of the PR it
just opened, posted as the PR's comment, and waits for it before printing the
URL. The PR review's posted form does the work: on the caller's own PR it stamps
the PR with `<!-- claude-pr-review-started -->`, launches the two votes, waits
for both, re-reads the head, and replaces the stamp with the
`<!-- claude-pr-review -->` comment in the format the review round reads. A
person asks for the same form to post the review of their own PR again on its
current head; that stamps and posts a new comment, and the round reads the
latest.

The kit no longer ships `pr-review.sh`, its libraries `subscription-auth.sh` and
`default-model.sh`, or the `SKIP_PR_REVIEW` kill switch. A person who wants no
review of a PR tells `/build:new-pull-request` so, and nothing stamps the PR.

This supersedes ADR 0012's mechanism, as its status line says. Its decision
stands: every PR the kit opens gets the Claude review, and the stamp, not
`## Review sources`, decides whether the round waits for it.

## Considered Options

**Keep the detached headless launcher: `pr-review.sh` starting a second
`claude -p` session in the background.** Rejected: it is a second Claude process
per PR, with its own sign-in, model default, logging, detach and argument
passing — about 1,250 lines of script, libraries, tests and docs that exist only
to start it. What it bought was a review independent of the author, and the
votes already give that: each runs in a fresh context, blind by its own rules
to what the author's session knows, so a review launched from that session is
just as independent.

## Consequences

The opening session waits for the votes before it prints the PR's URL, minutes
it used to hand back at once. It asks for the review after carrying a hold
forward, so a hold never waits on the votes.

The comment's format stays in the one piece that owns the review, the PR
review's posted form, because the review round parses it; `/build:new-pull-request`
states the review it needs and never names the skill.

A session that ends before both votes return posts nothing and leaves the stamp,
which the round reports as missing at its ceiling — what happened. The
review round and `await-reviews.sh` read the stamp and the latest comment
exactly as before.

A colleague's PR still gets nothing posted: the posted form refuses one whose
author is not the caller's login.

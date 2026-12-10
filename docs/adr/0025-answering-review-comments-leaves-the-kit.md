# Answering a PR's review comments leaves the kit

Partly superseded by [ADR 0026](0026-resolving-a-conflict-and-arming-auto-merge-leave-the-kit.md):
the plugin is now named `pr-upkeep`, and holds `/pr-upkeep:resolve-conflict`
and the auto-merge skill beside `respond`; the kit ships neither. The decision
stands.

Answering the review comments on a pull request is a plugin of its own,
`review-response`, that depends on nothing in the kit and that the kit never
names. Its one skill is mechanical: on the person's own PR it collects every
unresolved, unanswered review thread, review body and conversation comment,
whoever wrote it; applies each against the code, declines it with a reason, or
answers it; runs the tests related to the change; commits, pushes, and replies
on each comment naming its commit. It arms no auto-merge, applies no label,
files no issue, and writes no marker comment or PR-body block.

The kit no longer ships the review round: `/build:review-copilot`,
`build:review-round`, `await-reviews.sh`, `pr-body-left.sh`, or the
`kit-review-closed` and `kit-review-left` markers. With them goes everything
that read the round. `review:reviewer` reads whether automated reviews were
addressed from the PR's own threads — resolved, or answered by the author — and
`/build:resolve-conflict` no longer waits for a round to close.

This supersedes the round's mechanics as ADRs 0003, 0004, 0010, 0011, 0012
(both), 0020, 0021, 0023 and 0024 state them, as each one's status line says.

## Considered Options

**A separate plugin that depends on the kit.** It would keep the round's
verification and merge decision while moving its file. Rejected: the round
leaned on the kit's project rules, gates, auto-merge decision and other-repo
writing, on `tickets`' lean-ticket skill, on `base-show.sh`, on a hard-coded
Copilot login list and on the Claude review's marker. A plugin carrying those
dependencies installs only beside the kit and moves with every kit change, so it
could have no roadmap of its own — and which reviewers comment on a PR is the
project's choice, not the kit's.

**Keep the round in the kit.** Rejected for the same reason, and because what
it did beyond answering comments — arming auto-merge, holding and pinning,
filing design signals, waiting for reviews to land — were decisions about the
PR that its author is already present to make.

## Consequences

A comment is answered on its own thread, so a reviewer sees what became of
their comment where they left it, and the PR's author sees every decision in
the session's summary and can overturn one.

Nothing in the kit decides whether a PR's review findings let it merge. A PR the
kit opens is armed, held or merged by a person; `build:auto-merge` still decides
whether a kit pass may arm one at all.

The Claude review's `<!-- claude-pr-review -->` comment and its started stamp
stay: a later review reads them to report the Claude review as present,
missing or not run. The posted review is one comment among the PR's, answered
like any other — though it is posted under the PR author's own login, it
reports findings rather than answering a comment, so it is collected.

Copilot's findings, and a design signal a reviewer raises outside the diff, are
no longer collated across sources, filed or summarized by the kit.

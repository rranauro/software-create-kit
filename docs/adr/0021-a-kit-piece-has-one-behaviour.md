# A kit piece has one behaviour

Partly superseded by [ADR 0025](0025-answering-review-comments-leaves-the-kit.md):
the kit no longer ships `/build:review-copilot` or the round's summary named
below. The decision stands.

Partly superseded by [ADR 0022](0022-design-is-one-unattended-pass.md): the kit
no longer ships `/build:design`, so the paragraph on it below is history; the
`designer` agent is the one design pass. The decision stands.

Every kit prompt has one behaviour, and none takes an `unattended` or
`attended` argument. Where the plan, the criteria or a project rule leans one
way, a piece takes that option, records it on the issue's assumptions record
(`core:ticket-artifacts`) — or, on a piece that works only on a PR, where it
already records, such as the round's summary — and finishes. A person present
can steer it in conversation; that is never a gate of its own. A piece stops
for a person only where what comes next is a person's alone: a destructive act,
access the run lacks, a merge conflict whose sides disagree about behaviour, a
ticket that cannot be built as written, a commit to `main`. `docs/commands.md`
*Where a piece stops for a person* lists each one and why, and
`build:start-ticket` *A stopped ticket* (now `build:stop-ticket`, the skill that records a stop) stays the
one statement of how a stop is recorded.

So `/build:design` decides, records, and stores no `Designed unattended` opener,
`## Decided without confirmation` or `## Deferred to review` section; the
issue's assumptions record carries every choice instead, and the PR body links
it. `/build:review-copilot` arms auto-merge where nothing escalates, without
asking. `/build:resolve-conflict` resolves only mechanical conflicts and never
arms. `/build:new-pull-request` decides its split by concern. A worktree's server
boots only for the step that needs it and stops when that step is done.

This supersedes ADR 0017, whose deferral to review the assumptions record
replaces, and overturns part of ADRs 0007, 0010 and 0014, as each one's status
line says.

## Considered Options

**Two modes: a caller passes `unattended` when nobody is watching, and every
gate is written twice — a question to the person attended, a rule unattended —
with a question no rule settles deferred to review on the PR.** Rejected: every
piece carried two behaviours and every caller had to know which to ask for, so
the rule a run actually followed depended on a token nobody could see from the
PR. The deferral held the PR on a question the person could have read on the
issue before the PR existed, and an attended question about something the plan
already answered spent a person's attention on nothing. Once
`build:start-ticket` became the lead that runs with nobody answering, the rule
was the behaviour that mattered, and the question was the copy.

## Consequences

A person who wants to weigh in on a choice reads the assumptions record, on the
issue, before the PR merges — or steers the run while it is going. Nothing
holds a PR for a deferred question.

A choice the run derived can reach a PR a person then reverses. That cost is
paid at review with the work done, and every such choice is written down, so
none is made silently.

A server a person wants up for their own look is theirs to start; the kit
boots one only for a capture, a probe or a walk.

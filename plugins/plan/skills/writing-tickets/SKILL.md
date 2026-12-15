---
name: writing-tickets
description: Draft lean tickets that state the problem and the decision without freezing an implementation. Use when filing an issue or ticket — including into a repo other than the one you are working in — when another skill needs the ticket format, or when writing any text into a repo other than the session's.
license: MIT — Copyright (c) 2026 Ron Ranauro, https://github.com/rranauro/software-create-kit
---

# Writing Tickets

A ticket is a handoff to someone who will re-explore the current codebase before
they start. Write for that reader.

## Keep tickets lean

Capture the *decision* and the *why* — the agreed direction at the level of
intent — not a file-by-file implementation plan. Do NOT freeze file lists, line
numbers, or step-by-step instructions into the ticket.

Do NOT freeze the **implementation substrate** either: the data structure to
inspect, the input types, or a class shape like "a domain object over the
before/after HTML pair." Substrate choices read as settled decisions but are
usually guesses made without the code open, and once written down they reach the
implementer with an authority they never earned — whoever plans the
implementation is usually told not to relitigate the plan's reasoning. Say what must be true, not what to build it
out of.

## Title the defect, and tell the problem cost first

**A title names the subject and the property it violates today.** A title
written as the end state — "every page shows its title" — describes the fix:
the reader has to invert it to find the problem, and in a list of open issues
it reads as already done. "Some pages render without their title" is true
before the fix and false after it, and that is the check: a title that would
still be true once the fix lands is the wrong title.

**The problem is told in one order.** First who is affected and what it costs
them. Then, where the code has been read, one sentence on what the defect or
gap structurally is — where a concept is held in several places, how many hold
it and which of them agree; where it has not, the observed symptom stands in
that place and the structure is left to the design. Then the evidence: the
file, class or output that shows it. The cost says why the ticket matters; the
structural sentence says what kind of fix it wants, which the cost alone never
does.

**A cause nobody confirmed is not stated as one.** A cause named without the
code open reaches the planner as a premise, and a wrong one carries into the
criteria, which then ask for work the real defect does not need. Write what is
observed and what the user experiences, and leave the cause to surface when the
work is designed, where being wrong costs a conversation rather than a release.
A suspicion worth passing on is labelled as one, in the problem, never in a
criterion.

## State outcomes in domain vocabulary, not wire vocabulary

An acceptance criterion naming an HTML attribute, a JSON key, or a column header
silently picks that serialized form as the thing the implementer will go
inspect. Name the domain concept and let them find the representation the code
already uses.

> "Output `data-field` names are a superset of the input's" sends someone off to
> parse HTML. "The redesigned component must still declare every content field
> and collection the original declared" sends them to the schema the app already
> hydrates.

Same invariant, and only one of them costs a redundant parser. Frozen detail
rots as the repo drifts and becomes noise that has to be decluttered before real
work can start. A short ticket that survives is worth more than an exhaustive
one that misleads.

A criterion about a new surface may name its address — a new page's path, a new
command, a caller-facing route — because a consumer depends on that address
itself. What is read there is still stated as the domain concept.

This is the ticket-writing form of a rule the skill for checking a question is
fit to put to a person, where the session has it, states in
general — the register belongs to the reader, not to the pass that wrote it.
There the reader is a person being asked to decide now; here it is a future
implementer reading a stored artifact, which is why the criterion is what gets
translated rather than a question.

## Writing into another repo

A session works in one repo and sometimes writes into another — most often,
filing an issue against a tool while working in a project that uses it. **Text
written into a repo other than the one the session is working in names only what
that repo owns.** The project the work came from is "a consuming project". A path
from it becomes a neutral placeholder such as `web/`. A finding seen there is
stated as the behavior the target repo lacks, in the target's own vocabulary.
Title, body and criteria alike.

The target is the repo the write lands in — the one a `--repo` flag, a tracker's
project key, or an issue or PR URL names. The session's repo is the one its working directory belongs to.
Where they match, nothing here applies: a project's ticket on its own tracker
names its own code, paths and vocabulary.

Whether the target is public is not the test. Nothing can tell which names are
private, and a name written into a public repo survives in edit history,
title-change events and commit messages after the text is scrubbed. The draft is
the only place it can be kept out.

## Name the window when a criterion says "first"

`first`, `already`, `still`, `again`, `no longer` — each names a state over time,
and each is silent about the window it measures. "Show the welcome notice the
first time a theme goes live" does not say whether *first* means first ever, or
first since the site last had none. Both readings satisfy the sentence, and the
difference is invisible until a user takes the reversing path.

An unnamed window is what turns into a column. The implementer cannot derive an
answer whose boundaries they were never given, so they store one — a timestamp
hand-stamped at every path that might be the first — and the ambiguity becomes
schema, maintained by every future writer that has to remember to stamp it.

Name the window and the storage question usually answers itself, because a
window the existing rows already bound needs nothing new to hold it.

> "The owner sees the welcome notice the first time a theme goes live" — a
> column, because nothing says when the count resets.
> "The owner sees the welcome notice on taking a theme live with none live
> immediately before" — a read of rows that already say so.

Same outcome for the case everyone had in mind. Only the second says what the
owner sees after taking their site dark, which is the decision the ticket was
there to make.

## Only the acceptance criteria are binding

Everything else in the ticket — the direction, the key decisions, whatever
context got written down — is the best guess at the time of writing, by someone
who did not have the code open. A downstream plan may supersede it freely, and
doing so is neither a scope change nor a conflict. A plan that satisfies the
criteria by another route has not violated the ticket.

Say this explicitly when the ticket carries any implementation detail at all.
Without it, whoever plans the implementation reads the whole body as settled and will not
relitigate a guess that never earned that authority.

Revisit an acceptance criterion only when the *observable outcome* itself has to
change. Rewording one because the implementation went differently is how a
ticket stops describing anything.

## A criterion is a fence, not a route

Write each criterion with a **consumer** as its subject — the caller, the user,
the neighbouring system — and say what it must observe and where: what a user
sees, what a caller receives, or what is left stored. A criterion whose
subject is the code ("the section markers are answered by the HTML layer")
describes the fix in the grammar of an outcome, and exactly one route satisfies
it. That contradicts the rule above: a plan meeting the criteria another way has
not violated the ticket, so a criterion only one plan can meet is not a
criterion.

Three tests, all cheap:

- Could the implementer satisfy this and still have built the wrong thing? The
  fence is too low.
- Could they satisfy it *only* by making the change already in your head? It is
  a route. Move it into the problem statement, where it is explicitly
  non-binding.
- Could the person checking it find where to look without reading the code? If
  not, it has not named its surface. Ask this of every criterion, however the
  ticket will be planned — a criterion that names no surface is one nobody can
  check without first rebuilding the author's intent.

A ticket born from a diagnosis is where this goes wrong, because each finding
looks like a criterion waiting to be written. It is not. For a refactor the
fence is almost always **behavior preservation** — every consumer still receives
what it received, by whatever path — and one sentence naming those consumers and
the directions that must hold is often the entire binding set. A diagnosis
ticket carrying seven criteria has usually copied its findings across the line.

## Criteria no test can see

Some criteria can never get a test of their own, however they are worded,
because they ask no consumer to observe anything new. Tickets this skill did not
write still carry them, often on every ticket, and a ruling on one can only ever
say "go on without a test". So a run goes on past an untestable criterion of
these two kinds, and only these, without recording it as anything:

- **A guarded keep** — a keep criterion asking that existing behaviour holds,
  whose guard is the project's existing suite rather than a surface of its own:
  "every entry point behaves as today; existing specs stay green, unchanged in
  what they assert". A refactor's behavior-preservation fence above is often
  one. A reviewer checks it in the diff: the existing tests on
  that surface keep every assertion they had.
- **A process step** — a step the implementer takes, which no consumer
  observes: "before designing, re-count what the scan observed and amend the
  issue". A reviewer checks it where the diff or the issue shows the step taken.

Everything else that comes back untestable needs a ruling, which the run takes
as the criteria lean and records on the issue for a person to make: a change criterion stating what a consumer should observe; a change criterion stating a
property of the code's layout — "defined once", "no caller keys into the
config by symbol" — which is a route by the tests above, so its ruling is
usually a rewording only a person can make; and a keep criterion naming a
surface no test could get green.

**The kind is read from the criterion's text alone**, never from the plan —
the same text a reviewer judges it by.

## A bug says what it left behind, and what must keep working

This section applies to a bug and to nothing else. A ticket of any other kind is
not asked for either fact, and its format does not change.

A bug's failing case is one criterion. Two facts the failing case does not carry
decide whether the ticket can be designed without an assumption:

- **What the bug has already done to stored data.** A fix that stops new damage
  leaves the rows it already wrote wrong — a rewritten name, a missing derived
  value — and whether this ticket repairs them is a scope question. Unanswered,
  the design pass takes the option the criteria lean to and records that choice
  on the issue, and "decide in triage" leaves the same question
  for later. State one of: **nothing**; **handled by this ticket**; or **handled by a
  separate ticket**, named, which is then this one's blocker.
- **What must still hold after the fix.** One criterion naming the behavior that
  has to survive, beside the case that fails today, with a consumer as its
  subject like any other. A bug fix is not held for a look, so this criterion
  and CI are what stand between a derived design and `main`.

The first fact goes in the body, in domain vocabulary, as a sentence. The second
is binding, so it goes in the acceptance criteria.

## Slice a body of work vertically

When one conversation produces several tickets, the split is a design decision,
not clerical work — and the wrong split is what makes a sequence of PRs
unreviewable.

**Each ticket cuts a narrow but complete path through every layer it touches.**
Storage through interface, with its tests. A finished slice is demoable or
verifiable on its own. Do not file "the models," then "the endpoints," then "the
screens" — nothing is verifiable until the last one lands, and the reviewer of
the first has no way to tell whether it was right.

**Prefactoring is its own slice, filed first.** Make the change easy, then make
the easy change — as two tickets, so the mechanical move is reviewable without
the behavior change buried inside it.

**Wide mechanical refactors are the exception.** Renaming a column, retyping a
shared symbol — anything whose blast radius fans across the codebase can't be
made vertical without touching everything at once. Sequence those expand →
migrate in batches → contract, each phase its own ticket, and say so rather than
forcing a slice that doesn't exist.

**Give each ticket its dependencies.** Which tickets must finish before this one
can start. A ticket with none can start immediately, and that's the ordering the
set actually has. For a chain, base each PR on its blocker's branch — GitHub
retargets automatically when the blocker merges.

This skill records those dependencies as prose only. When a whole set is being
filed at once, a skill for cutting work into a dependency-ordered set of tickets
does it, where the session has one; a workflow may add its own machine-readable
form of the edges on top.

**Title them in the project's own vocabulary** — the words the codebase and its
docs already use, not coined jargon. A term that turns out to be fuzzy is a
question for the conversation that produced these tickets, not something to
settle by picking a name here.

## Format

**Use the project's ticket format if it has one.** Check, in order:
`.github/ISSUE_TEMPLATE/`, a ticket/issue convention in `AGENTS.md`, `CLAUDE.md`
or `CONTRIBUTING.md`, and failing those, the last few tickets on the tracker
*Where tickets go* finds, to infer the house style — sections, labels, and
whether closing keywords are expected. Match it.

The sections below are the fallback when the project has no format of its own.
The leanness rules above apply either way: whatever the template's headings, do
not fill them with file lists or substrate choices.

```
Title: [the subject and the property it violates]
Labels: [relevant labels]
---
## Problem / Motivation
[Cost to whom; structure; evidence]

## Proposed Approach
[The agreed direction at the level of intent and key decisions. NOT a file-by-file plan.]

## Acceptance Criteria
- [ ] [Specific, verifiable outcomes]

## Dependencies
[Other issues that must come first, or that this unblocks]
```

## Where tickets go

A ticket is filed on the tracker the project declares, and nowhere else:

- **The project's own instructions name it.** Read its instruction files —
  `AGENTS.md`, `CLAUDE.md` and a per-developer `CLAUDE.local.md` — at the
  repository root and in the sub-project the work is in, whether or not the
  session loaded them. A `## Tickets` section, or a line such as
  `tickets: GitHub issues on owner/repo`, `tickets: Linear team ENG` or
  `tickets: docs/tickets/`, names it; so does a sentence saying where tickets
  are filed. Where two name different trackers, the file nearer the work wins,
  and at one level a per-developer file wins over a shared one.
- **With none named there**, an installed skill for the project's own workflow
  may name the tracker it files into. Use that one.
- **With neither, nothing is filed.** Draft the ticket as text and tell the
  person where it would go once the project's instructions declare a tracker.
  Never guess one.

File with whatever the session has that reaches the tracker — a CLI such as
`gh`, a connector, a file written into the named directory. If nothing reaches
it, say so and give the draft as text.

Present the draft for approval BEFORE filing anything, and ask the person to
confirm before each one is filed. File tickets one at a time so the person can
review each.

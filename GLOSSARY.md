# Claude Kit

The commands that carry a ticket from filing to an open PR without anyone
watching. The language below is what those commands read off an issue: the axes
that decide whether a ticket may start, how its result is judged, and what must
happen before it merges.

## Language

### Ticket axes

**Kind**:
How a ticket's acceptance is asserted. Exactly one per ticket, applied when it
is filed.
_Avoid_: type, category, class

**bug**:
A kind whose acceptance is a failing test that goes green.

**enhancement**:
A kind whose acceptance form is `bug`'s — a test written from the acceptance
criteria that goes green. The two differ only in whether the behavior existed
before, which is provenance rather than assertion, so nothing downstream
distinguishes them.
_Avoid_: feature, new capability

**improve-codebase**:
A kind whose acceptance is behavior preserved across the change, as
`technical-debt`'s is, applied only by the
`hygiene:improve-codebase-architecture` scan. It carries the object-shape counts
the scan observed — the project's codebase-design skill's, or the scan's own
where it configures none — for whoever reviews the change to check it against,
not as criteria.
_Avoid_: refactor, cleanup

**technical-debt**:
A kind whose acceptance is behavior preserved across the change. The same
subject as `improve-codebase`, reached by any route but the
`hygiene:improve-codebase-architecture` scan — a human noticing, or a spec-pruning
pass filing what it proved. On a prune ticket the acceptance is vacuous, since a
deletion cannot change behavior.
_Avoid_: refactor, chore

**user-experience**:
A kind whose acceptance is someone looking at the result. A ticket with no kind
is read the same way, since acceptance nobody characterised cannot be assumed
assertable.
_Avoid_: reading it as a kind an agent cannot *run* or *design*

**ready-for-human**:
A ticket for a person to take rather than an agent. The walkthrough ticket
carries it, beside `user-experience`, and the pair is how the kit tells that
ticket from a slice. Says nothing about whether the brief is settled.
_Avoid_: reading it as "ready", "vetted", or "approved"

**epic**:
The parent the slices were cut from. A container with no implementation of its
own. A claim about the ticket's kind, fixed when it is filed — by a person, or
by the kit over every set it cuts, a `hygiene:improve-codebase-architecture`
run's included. Every epic the kit files takes the one form `core:epic` owns,
so its children are found the same way whatever cut the set.
_Avoid_: parent, umbrella, tracking issue

**kit-blocked**:
The brief is finished and the world is not ready — a credential, a vendor
account, a decision outside the approach, a step no agent should take alone. Set
and cleared by a person; the commands read it and refuse to remove it.
_Avoid_: blocked, on hold

**kit-blocked-by**:
A parsed marker in a walkthrough ticket's body naming every slice of its set.
How a slice's PR finds the walkthrough ticket that takes its look;
`build:ticket-pipeline` *Naming its slices* owns the format. No other ticket
carries it; a set's issue-to-issue blockers are native links instead.

**walkthrough**:
Someone exercising the finished thing in the running app and reporting what is
wrong. The only way a set's *integrated* result is judged, since no slice's
criteria reach it. Both the step-by-step check `build:walk-ticket` runs on a branch and the ticket
`build:ticket-pipeline` cuts to hold one.
_Avoid_: smoke test, QA pass, manual test, demo

**kit-hold**:
The finished PR does not merge on its own — a person is in charge of it. Usually
because it must be walked in the running app first; also because someone declined
auto-merge and means to merge it themselves. A slice whose set has an open walkthrough
ticket is not held for a look: the walkthrough ticket stands in for it, taking
the look once over the composed feature after every slice merges. Set on the
issue by a person and transcribed onto the PR, or written straight onto the PR
by a person when the decision is made after it exists.
Cleared only by a person, never by the pass that set it. Once applied, it holds
the same way whatever the kind, and whoever set it.
_Avoid_: hold, do-not-merge

### Writing a criterion

**Fence**:
An acceptance criterion stated as what a consumer of the change must observe,
so any implementation that produces it satisfies the ticket. What a criterion should be. `plan:writing-tickets` is the
one statement of the test that tells a fence from a route. Distinct from the
fence `plan:grilling` draws, which bounds a change's scope rather than a single
criterion.
_Avoid_: requirement, guard, constraint

**Route**:
An acceptance criterion only one implementation can meet — the author's fix
written in the grammar of an outcome, usually with the code as its subject. Not
a criterion at all: it belongs in the problem statement, where it is
non-binding.
_Avoid_: prescription, implementation detail, how-to

**Observable surface**:
Where a criterion's consumer observes its outcome: what a user sees, what a
caller receives, or what is left stored. `plan:writing-tickets` asks every
criterion to name one.
_Avoid_: endpoint, interface

**Change criterion**:
An acceptance criterion asking for behaviour the base lacks. A test proving it
is red before the change and green after.

**Keep criterion**:
An acceptance criterion asking that existing behaviour still holds. A test
proving it is green before the change and still green after.
_Avoid_: regression criterion

**Frozen test**:
An acceptance test `build:implementer` writes from the criteria alone and
commits before any code, one file per criterion, that nothing may change while
the ticket is built and verified. It stays frozen until its fold.
_Avoid_: locked test, golden test

**Fold**:
Moving a ticket's frozen tests, their assertions' meaning unchanged, into the
test files organized by behavior, before the PR opens. `build:implementer` makes
it, `build:verifier` compares it with the frozen tests, and one that fails is
undone.
_Avoid_: merge, consolidate, refactor

### Asking a human

**Entry point**:
A path by which work enters the system — an upload, a generated response, an
external client, a command. Not a caller: a caller is the code symbol that
invokes something, an entry point is the way in that reaches it. A codebase that
is not an application has entry points too; its commands are them.
_Avoid_: use case, call site

**Reach**:
The entry points a decision touches. The evidence a question put to a person
carries. Established from the code; whether any of them is travelled is the
reader's to weigh, and no pass asserts it. `plan:asking-a-human` is the one
statement of the test it belongs to.
_Avoid_: impact, blast radius, criticality

**Cost**:
What a scan candidate names about who pays — the caller it burdens, or the
change it makes harder. Distinct from its reach, the entry points that get to
it; a card carries both.
_Avoid_: impact, blast radius

**Stakes**:
What a wrong change would cost and whether it can be undone, judged regardless
of how likely the change is to be wrong. Distinct from reach, the entry points a
decision touches, and from cost, what a scan candidate burdens.
_Avoid_: risk, impact, blast radius

**Advice**:
What a review tells a pull request's reviewer, from independent votes: **trust
automation** when none asks for a look, **requires investigation** when any one
does. Advice only — it approves nothing, and nothing but the votes moves it.
_Avoid_: HITL required, verdict (a reclaim pass's conclusion), approval

### Judging a spec

**Load-bearing**:
A property of a single test: breaking the production code it covers breaks the
test. Distinct from coverage, which says only that the line ran. The project's
load-bearing tests skill owns the full statement — in a Rails project,
`rails:rails-load-bearing-specs`; with none configured, this definition stands.
_Avoid_: coverage, covered, exercised, tested

**Excludable**:
A property of a single load-bearing test: the path it holds up runs rarely and
running it costs something real, so the default run may skip it. It is tagged,
never deleted, and runs when asked for. Distinct from deletable, which is a
finding that the test adds nothing. `rails:rails-excludable-specs` is the one
statement of it.
_Avoid_: slow, quarantined, pending, skipped

**Subsumed**:
A property of one load-bearing test relative to another, its covering test:
every break the test notices, the covering test notices too. Shown by running
both, never by how alike they read. Distinct from load-bearing, which a subsumed
test still is; from excludable, which keeps a test and tags it; and from
deletable, which finds a test adds nothing on its own — a subsumed one adds
nothing its cover does not. `/hygiene:prune-specs` is the one statement of it.
_Avoid_: duplicate, duplicative, redundant, overlapping, covered

**Misplaced assertion**:
An assertion inside a request test that notices a break in something a lower
layer computes — a derived value, a callback's effect — so the behavior is held
up at the wrong layer. Its unit is the assertion, not the test. An assertion
about what the endpoint was sent, returned or persisted as given is the request
test's own contract and never one. Distinct from load-bearing, which its test
still is once the assertion goes; and from subsumed, which compares two tests —
this compares an assertion with the layer that owns what it checks.
`/hygiene:prune-specs` is the one statement of it.
_Avoid_: wrong-layer test, leaky spec, over-asserting, redundant, duplicate

**Over-stubbed**:
A property of one test that stubs a real collaborator of its subject: a break in
that collaborator's real implementation goes unnoticed by every test covering
the subject. Shown by running, never by counting stubs — some isolation hides
nothing. Distinct from a tautology, which passes whatever its subject does; an
over-stubbed test exercises a real subject and may be load-bearing over it, and
is blind only to what its stubs replace. It is filed for rewrite, not for
pruning. `/hygiene:prune-specs` is the one statement of it.
_Avoid_: over-mocked, mock-heavy, hollow, isolated, brittle

### Judging object shape

**Accreted interface**:
An object whose interface has grown one member per caller rather than as an API.
The project's codebase-design skill owns the full statement — in a Rails
project, `rails:rails-codebase-design`; with none configured, this definition
stands, as `build:shape-reviewer` applies it.
_Avoid_: undertow, sprawl, bloat, god class, public surface

**Contested finding**:
A shape finding with two or more fixes that survive the axis, none clearing a
count another still fires, so only their reach separates them. The pass that
judges it never picks an After; the lead taking the ticket, or a person, does.
`build:shape-reviewer` is the one statement of it.
_Avoid_: close call, toss-up, ambiguous finding

### Reclaiming a worktree

**Verdict**:
What a reclaim pass concluded about one worktree, combining three independent
answers into an action: `reclaim`, `reclaim-keep-branch`, or `hold`. A person
sees it before anything is reclaimed, unless they named the worktree.
_Avoid_: status, eligible, stale

**Free**:
The worktree holds no work — nothing uncommitted, and no lock. Decides the
directory and nothing else, because a checkout is restorable and a branch is
not.
_Avoid_: idle, clean, abandoned, unused

**Accounted**:
The remote has received the branch's exact tip. The only question that decides
whether a branch may be deleted, and the only one a local test cannot answer.
_Avoid_: merged, safe to delete

### States a command produces

**Assumption**:
A question no rule settles, met by a kit piece with nobody to ask —
`build:designer`, `build:implementer` and the prompts they call. The
piece takes the option the plan and criteria lean to, records it on the issue's
assumptions record, and keeps going — it holds nothing; the verifier and the
person read it before any PR exists. A person present can steer the piece
instead; there is no second mode in which it asks.
_Avoid_: guess, deferred question

**Assumptions record**:
The one comment on an issue, kind `assumptions` in `core:ticket-artifacts`, that
every piece on a run appends its assumptions to and none rewrites. Each item
names the piece, the question, the option taken, the options not taken and the
reason.
_Avoid_: decision log, assumptions file

**Stop**:
A pass that cannot continue without a person, recorded where a person sees it: once
its PR exists, a comment on the PR; before, a comment on the issue and the mark
the project declares. Visible, reasoned, and resumable. `build:stop-ticket` is
the one statement of it; `docs/stops.md` lists where one happens, and
why.
_Avoid_: park, block, fail, skip

**Checkpoint**:
A running ticket's last-reached step, head and worktree, kept on the issue
while the run lasts. Unlike a Stop, it records no decision: one left behind by
an ended run means the run was cut off, and a re-run resumes it.
`build:start-ticket` keeps it.
_Avoid_: progress comment, heartbeat, status

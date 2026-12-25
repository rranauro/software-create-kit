# build

The ticket-to-PR pipeline: take one GitHub ticket, named by its number, to an
open PR in an isolated worktree, through the designer, implementer and verifier
agents, recording every assumption on the issue. Reviewing and merging the PR,
walking the branch in the running app, and reclaiming the worktree stay a
person's.

## Install

```
/plugin install build@software-create-kit
```

It installs `plan`, `core` and `review` as its dependencies. It needs GitHub
(via `gh`), git worktrees, and a test suite it can run one file at a time.

## Commands you type

- Ask Claude to build a ticket by its number — "let's build ticket 41".
- `/build:walk-ticket <n>` — walk a built branch, or a catch-all polish ticket, in the running app, one step at a time.
- `/build:new-pull-request` — commit leftover work by concern and open a PR wired to its issue.
- `/build:setup-worktrees` — print a proposed `## Worktrees` section for the project; writes nothing.
- `/build:worktree-reclaim [target]` — reclaim a worktree by branch, path or PR number, or sweep them all with your confirmation.

[Worktrees](../../docs/worktrees.md) walks through declaring a project's own
worktree recipe, links and server. [Where a piece stops](../../docs/stops.md)
lists every point where a kit piece stops for a person, and why a person is
needed there; [Labels](../../docs/labels.md) says why every label is written
after the record it stands for, and what a pass does when it cannot apply one.

## What it reads in `CLAUDE.md`

`## Worktrees`, `## Stopped tickets`, `## Tickets`, `## Design skills`, `## Working files`.

## Why it works this way

**The designer grounds a ticket in the code.** Work that arrived instead of
work you started gets the same rigor from the same pass. An issue can reach an
agent having never been grilled, and the decisions nobody asked about come back
as follow-up tickets. More than one follow-up per ticket doesn't converge. So
the designer grounds in the code before an approach is priced, since once one
exists, widening means re-pricing. What the code cannot settle it takes as the
criteria lean and records on the issue's assumptions record, where a person
reads it before the PR merges. The facts about a ticket — its kind, who writes
it, what blocks it — come with it when it is filed, from whoever knows them
then, rather than from a later pass re-deriving them.

**The pass closest to implementation wins.** Neither `/plan:architect` nor the
designer is the final word on scope: architect draws the boundary with no code
open, and the designer is the first one actually reading what has to change —
so if design finds the boundary in the wrong place, it says so. It still builds
to the boundary as written and records the scope question on the assumptions
record, so the PR matches the ticket it closes and the person decides whether
the boundary moves; a ticket no option can build as written stops instead.

**Converging isn't the same as being right.** A design conversation converges on
whatever it drifted toward. The designer ends with an adversarial pass over the
chosen direction before the plan gets written, on the theory that the decision
nobody argued about is the one most likely to be wrong.

Techniques are the easy part. Everything between them is where the workflow
lives:

- **Sequence and gates.** `build:start-ticket` is a lead, not a technique. It
  knows the plan is settled before anything is built, that a verifier checks the
  implementer's work before the PR exists, and that its run ends once the PR is
  open. The ordering is the content — it's what stops you skipping the
  uncomfortable step because the code looks fine.
- **Acceptance tests are frozen, then folded.** A test the build may edit bends
  to fit the code, so the acceptance tests are written from the criteria alone,
  one file per criterion, and no one touches them until the verifier is done.
  But a criterion says what one change must achieve, and a suite says what is
  true now: merged as they are, those files pile up by ticket, and nobody can
  read how one behavior works. So before the PR opens the implementer folds them
  into the files organized by behavior. The verifier, which did not do the
  fold, compares it with the frozen tests, because a moved test can lose its
  meaning and still pass. A fold that fails is undone, and the PR says so.
- **Detection, not prevention, for how a feature turns out.** A ticket's
  acceptance criteria are asserted on that ticket. Nothing asserts how the
  slices *compose* — whether the finished feature reads well — because that is
  not knowable until they exist. The tempting answer is a gate: hold the slices
  until someone looks. It costs every slice's run to the PR to buy one
  verification, and a gate needs a spec, which this class of finding has none of
  until the feature exists. So `build:ticket-pipeline` cuts a walkthrough ticket
  instead — blocked by every slice, for a person, its acceptance the walk
  itself. The slices merge before anyone looks and a bad result is found
  afterward. That is the trade, taken deliberately: the finding arrives late,
  and in exchange it arrives at all, on a ticket that, once the walk's findings
  are pasted in, is run with `build:walk-ticket` as a catch-all. A set with any
  `user-experience` slice always gets one, unasked: that slice's own acceptance
  is a look, the slices merge unattended, and without the ticket nobody ever
  takes it. Any other set gets one only where its composed behaviour needs a
  person's look, and by default none. So no slice of a set with a walkthrough
  ticket is held for a look either — not by a person's hold on the slice:
  the walkthrough ticket is blocked on every slice, and a slice held for the
  look only that ticket takes would never merge. A hold for doubt is not a
  look, and still applies.
- **Handoff across a context boundary.** The designer stores a plan on the issue
  it belongs to, and nowhere else, from a context of its own, so
  `build:start-ticket` implements it in a clean window, against the repo the
  plan was written for. Storing it on the issue is what makes the boundary
  crossable by someone other than you: another machine, a second developer, a
  CI runner, a worktree that has since been deleted. The store crosses that
  boundary rather than banking decisions: a plan that sat a week is a
  prescription written against code that has moved — the same argument that
  keeps solutions out of tickets.
- **Worktree plumbing.** `git worktree add` gives you a checkout missing every
  gitignored file the app needs to boot. The kit has Claude Code make each
  worktree, or applies the same declarations itself where Claude Code's tool is
  unavailable, so the `.worktreeinclude` and `worktree.symlinkDirectories` you
  declare bring them back, and `build:start-ticket` enforces one worktree per
  issue — two is a trap that hides your own changes.
- **Nothing to adopt.** No label vocabulary, no triage states, no `docs/agents/`
  config, nothing written into a file you track. Where the kit offers to
  remember a setting it is your `CLAUDE.local.md` or nowhere, and a rule you
  state in your own words about labels, merging or PR bodies beats the kit's
  default. These commands read issues and open PRs; how you triage, label, and
  run your process stays yours.

## Licence

MIT — see [LICENSE](../../LICENSE), and the plan plugin's
[Every piece names its author](../plan/README.md#every-piece-names-its-author).

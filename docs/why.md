# Why I built this

**Better designs, not faster typing.** `/plan:architect` and the designer are the
foundation — an argument with the model about the problem, and then a grilling
of the shape of the answer, before any code exists. What comes out is a design that's
easier to debug and needs less hand-holding, which is what makes it reasonable to
hand the coding to the model.

They're deliberately separate. A conversation that has somewhere to be stops
being a conversation: if every session ends in tickets, the model starts
narrowing options in turn two so a decision can be reached. `/plan:architect` is
allowed to end unresolved. The designer is where rigor is unconditional, and it
runs only once there is a ticket saying what is being built. It runs with no
person to argue with, so the argument about the shape of the answer is a
grilling pass it runs on its own choice; a person who wants to argue it grills
the stored plan with `plan:grilling`.

Work that arrived instead of work you started gets the same rigor from the same
pass. An issue can reach an agent having never been grilled, and the
decisions nobody asked about come back as follow-up tickets. More than one
follow-up per ticket doesn't converge. So the designer grounds in the code
before an approach is priced, since once one exists, widening means
re-pricing. What the code cannot settle it takes as the criteria lean and
records on the issue's assumptions record, where a person reads it before the
PR merges. The facts about a ticket — its kind, who writes it, what blocks
it — come with it when it is filed, from whoever knows them then, rather than
from a later pass re-deriving them.

Neither pass is the final word on scope. **The pass closest to implementation
wins:** architect draws the boundary with no code open, and the designer is the
first one actually reading what has to change — so if design finds the boundary
in the wrong place, it says so. It still builds to the boundary as written and
records the scope question on the assumptions record, so the PR matches the
ticket it closes and the person decides whether the boundary moves; a ticket
no option can build as written stops instead.

**Reviewing became the bottleneck.** Once construction got cheap, review was what
ate my time. GitHub is the substrate here, so the workflow automates that phase
where it can: Copilot reviews the PR the moment it opens, a Claude review
does too on every PR the kit opens, posted by the session that opened it.
Answering what they find is the author's, and a plugin of its own: which
reviewers comment on a PR is the project's choice, not the kit's.

**A bot review before a human one changes what humans do.** Findings verified
against the code land while the PR is still warm, so reviewers stop requesting
changes for things a bot would have caught and spend their attention on in-app
testing instead. Ask for the same review on any PR of your own — one the kit did not
open, or one whose HEAD moved enough that a second pass is worth it — and it is posted
there too.

## What the orchestration adds

Techniques are the easy part. Everything between them is where the workflow lives:

- **Sequence and gates.** `build:start-ticket` is a lead, not a technique. It
  knows the plan is settled before anything is built, that a verifier checks the
  implementer's work before the PR exists, and that its run ends once the PR is
  open. The ordering is the content — it's what stops you skipping the
  uncomfortable step because the code looks fine.
- **Detection, not prevention, for how a feature turns out.** A ticket's
  acceptance criteria are asserted on that ticket. Nothing asserts how the
  slices *compose* — whether the finished feature reads well — because that is
  not knowable until they exist. The tempting answer is a gate: hold the slices
  until someone looks. It costs every slice's run to the PR to buy one
  verification, and a gate needs a spec, which this class of finding has none of
  until the feature exists. So `build:ticket-pipeline` cuts a walkthrough ticket instead
  — blocked by every slice, for a person, its acceptance the walk itself. The
  slices merge before anyone looks and a bad result is found afterward. That is
  the trade, taken deliberately: the finding arrives late, and in exchange it
  arrives at all, on a ticket that, once the walk's findings are pasted
  in, is run with `build:walk-ticket` as a catch-all. So no slice of such a set is held for a look either
  — not by a person's hold on the slice: the walkthrough ticket is blocked on every
  slice, and a slice held for the look only that ticket takes would never merge. A hold for doubt is not a look, and
  still applies.
- **Handoff across a context boundary.** The designer stores a plan on the issue
  it belongs to, and nowhere else, from a context of its own, so
  `build:start-ticket` implements it in a clean window, against the repo the plan was written for. Storing it
  on the issue is what makes the boundary crossable by someone other than you:
  another machine, a second developer, a CI runner, a worktree that has since been
  deleted. The store crosses that boundary rather than banking decisions: a plan
  that sat a week is a prescription written against code that has moved — the same
  argument that keeps solutions out of tickets.
- **Worktree plumbing.** `git worktree add` gives you a checkout missing every
  gitignored file the app needs to boot. The kit has Claude Code make each
  worktree, so the `.worktreeinclude` and `worktree.symlinkDirectories` you
  declare bring them back, and `build:start-ticket` enforces one worktree per
  issue — two is a trap that hides your own changes.
- **Nothing to adopt.** No label vocabulary, no triage states, no `docs/agents/`
  config, nothing written into a file you track. Where the kit offers to remember
  a setting it is your `CLAUDE.local.md` or nowhere, and a rule you state in your
  own words about labels, merging or PR bodies beats the kit's default. These
  commands read issues and open PRs; how you triage, label, and run your process
  stays yours.
- **A review that distrusts its reviewers.** `review:reviewer`'s advice comes from
  two votes, each in a fresh context and each blind to something: one judges the
  diff against the ticket's criteria without the plan, the PR body or any other
  review, the other judges what being wrong would cost without the PR's intent.
  Neither can be talked round by the author's framing, and each reason to
  investigate names the vote it came from.

## The ideas behind it

Three opinions do most of the work here.

**Tickets should state the problem, not the solution.** `plan:writing-tickets` pushes
the outcome into vocabulary the app already has — not "output `data-field` names
are a superset of the input's," which sends someone off to write a parser, but
"the redesigned component must still declare every field the original declared,"
which sends them to the schema.

**Behavior decisions belong with the human, not the model.** Model, domain object,
or service is a structural call you live with, so a Rails project's placement skill,
`rails:behavior-placement`, hands you
the priority order and the smells that mean you got it wrong — the loudest being
a `Service.call(model:, …)` whose body mostly reads from `model`.

**Converging isn't the same as being right.** A design conversation converges on
whatever it drifted toward. The designer ends with an adversarial pass over the
chosen direction before the plan gets written, on the theory that the decision
nobody argued about is the one most likely to be wrong.

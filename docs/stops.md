# Where a piece stops for a person

Every kit piece has one behaviour. Where the plan, the criteria or a project
rule leans one way, it takes that option, records it on the issue's assumptions
record (`core:ticket-artifacts`), and finishes; a person present can steer it in
conversation. It stops only where what comes next is a person's alone — listed
here, each with why. Each prompt states its own stops, and records one as
`build:stop-ticket` says; this page indexes them, with the reason a person is
needed.

A run that ends before its PR without deciding to — cut off mid-step — is not
a stop. A reader of the issue after a run, such as a wrapper that runs many
tickets, tells the two apart by marker, needing nothing from the run's
transcript: `<!-- kit-stop -->` means the kit stopped the ticket and a person
decides; `<!-- kit-run -->`, the checkpoint `build:start-ticket` keeps while it
runs, still on the issue once the run has ended means it was cut off at the
step it names, and a re-run resumes the committed work. Each run posts its
`kit-run` comment fresh, so its `createdAt` is the run's start: a `kit-stop`
created after it means a stop, and one created before it is an earlier run's.
A PR from the branch the `kit-run` comment names, created after it
(`gh pr list --head <branch> --state all --json createdAt`), outranks it: that
run reached its PR. Where two `kit-run` comments are on the issue, the newer by
`createdAt` is the run's.

- **A ticket with no testable acceptance criteria, or no out-of-scope** —
  `build:start-ticket`, `build:designer`. A criterion the run wrote
  is one nobody agreed to, and a design with nothing to be wrong against is
  only unreviewed.
- **A ticket unbuildable as written** — `build:designer`: no option
  the plan could lean to meets the criteria. Widening, narrowing or splitting
  changes what the ticket commits to, which only its owner can agree.
- **An issue already fixed, a duplicate, or one the project's rules say not to
  build** — `build:designer`. Closing an issue or applying the
  project's handling for it is the owner's decision; the stop names the
  evidence.
- **A `kit-blocked` ticket, or a blocker no merge will close** — a credential,
  a vendor account, a change in another repo; `build:start-ticket` for the first,
  `build:designer` for the second.
  The run lacks the access, and clearing the block is the person's statement.
- **A ticket with a native blocker not closed as completed** —
  `build:start-ticket`, before it makes a worktree. Building over an unmerged
  sibling duplicates it or finds its code missing, so nobody present lifts it;
  the blocker closing as completed, or a person removing the link, does. A
  lookup that fails stops too: a blocker the run could not see is not cleared.
- **A walkthrough ticket** — `ready-for-human` and `user-experience` together;
  `build:start-ticket`, pointing to `/build:walk-ticket`. Its acceptance is a
  person walking the composed feature, which no run can do for them.
- **A migration that needs production reconciled** — `build:designer`,
  `build:implementer`. Production data is not the run's to touch.
- **A gate the run cannot satisfy, or a commit hook that refuses** —
  `build:implementer`. Routing around a gate (`--no-verify`) is never the run's
  call; the person decides what the gate is for.
- **A folded acceptance test edited since its fold** — `build:start-ticket`, on a
  re-run of a ticket whose earlier run had folded its tests. The re-run undoes
  the fold to build against the frozen tests, and cannot where a later edit
  conflicts with that or the frozen files do not come back as they were. Which
  version of the test stands is a person's choice. It is cleared by the frozen
  files being back on the branch as the acceptance-tests commit has them, with
  the folded copies gone.
- **Committing to `main` or `master`** — `/build:new-pull-request`, which names
  the branch. Nothing commits to the base directly; the work belongs on a
  branch a person can review.
- **Reclaiming a worktree or deleting a branch** — `build:worktree-reclaim`, and
  `review:reviewer` and `build:walk-ticket` before they invoke it. Removing a
  checkout or a branch can lose unpushed work, so a person confirms each one.
- **A skill a person drives step by step** — `build:walk-ticket` presents one
  step and stops for the person's report, confirms its list before the walk,
  and asks before re-arming a step a later commit may have invalidated; it
  takes each problem from the person, asks before each edit, and asks whether
  the issue is done before its PR. What is checked is what a person sees in the
  running app, and the intake is theirs, so it has no plan to lean on.
- **Posting a review's author questions and probe screenshots on a PR** —
  `review:reviewer`. A comment on someone's PR speaks in the reviewer's name, so it
  posts nothing unasked.
- **Writing the `## Worktrees` declaration** — `/build:setup-worktrees` only
  drafts it, and only a person starts it. The lines are commands the kit later
  runs on the project's behalf; a pass that drafted its own would be granting
  itself them.
- **Creating a label, or a write the session's permissions refuse** — every
  piece. A pass may not mint repo-wide vocabulary or route around a refusal; it
  reports what did not land ([labels](labels.md)).

`land`'s skills are not kit pieces, but stop on the same ground. Where the
two sides of a merge conflict disagree about behavior,
`/land:resolve-conflict` aborts the merge, pushes nothing and says why on
the PR: choosing between two changes' intents is a decision no plan settles. So
is a resolution whose check fails, a branch that has diverged from its remote,
a worktree that is locked or dirty (someone's work in progress), a head someone
pushed to since the resolution, and a PR whose head lives in a fork, which only
the fork's owner can push to. `land:auto-merge` leaves a PR that carries
`kit-hold` unarmed for a person to merge, unless a required `## Hold check`
keeps it from merging while the label is on; only a person removes the label.

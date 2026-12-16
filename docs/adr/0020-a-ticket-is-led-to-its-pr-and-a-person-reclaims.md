# A ticket is led to its PR, and a person reclaims its worktree

Partly superseded by [ADR 0025](0025-answering-review-comments-leaves-the-kit.md):
the kit no longer ships `/build:review-copilot`; a person answers a PR's review
comments and decides its merge. Partly superseded by
[ADR 0032](0032-a-ticket-is-never-built-over-its-blocker.md): `build:start-ticket`
reads a ticket's native blocker links and stops on one not closed as completed.

Partly superseded by [ADR 0032](0032-a-set-links-its-blockers-natively.md):
a set's tickets now carry their blockers as native GitHub links too, beside the
prose.

`build:start-ticket` takes one ticket, named by its number, to an open pull
request: it makes the worktree, has the `designer` settle a plan where the issue
has none, and has the `implementer` and `reviewer` build and check it, recording
every choice nobody was there to make on the issue. Its run ends once the PR is
open. So the kit no longer ships the phase pipeline that took a ticket from
selection to a merged PR: `/build:ship-ticket`, `build:ticket-loop` and its phase
files, the `ticket-phase`, `test-writer` and `reclaim-sweep` agents, and
`build:startable-tickets`, which chose a backlog's next ticket for a `/loop` over
`/build:ship-ticket`. With them go what only they read: the routing labels and
the `kit-blocked-by` marker on every ticket, the frozen acceptance tests and the
project's `## Frozen tests` declaration, and the wait for the merge.

Nothing reclaims a worktree on its own any more. `build:worktree-reclaim`
reclaims the worktree a person names, or sweeps them all and acts on the
verdicts a person confirms. The branch rule of ADR 0002 is unchanged.

This supersedes ADR 0018 and ADR 0019, whose sweep no longer exists, and
overturns part of ADRs 0001, 0010, 0012 (the security finding), 0013, 0016 and
0017, as each one's status line says.

## Considered Options

**Keep the pipeline beside `build:start-ticket`.** Rejected: two leads for the
same ticket would each need their own stops, holds and worktree rules, and every
prompt that cites one would have to say which. The pipeline's selection, phase
hand-backs, frozen tests and merge wait existed to let a ticket go from backlog
to merge with nobody present, and that is the reach this change gives up: a
person names each ticket and owns its PR from the moment it opens.

**Keep an automatic sweep, run by `build:start-ticket` before it makes a
worktree.** Rejected: the sweep was safe only because of the marker every kit
step wrote and the "finished" test on each worktree's own PR (ADRs 0018, 0019),
and both existed to keep an unattended pass off work it could not see the
owner of. A run that ends at an open PR leaves every worktree it made in
flight, so a sweep at the next run's start would have nothing finished to take
that a person would not reclaim as easily, and everything it might take wrongly.

## Consequences

Worktrees accumulate until a person reclaims them. `/build:worktree-reclaim` with
no target shows every worktree's verdict first, so clearing them is one
confirmed sweep.

A PR the lead opens is reviewed, merged, and carried through any conflict by a
person: `/build:review-copilot` runs its review round and arms auto-merge, and
`/build:resolve-conflict` is run by hand.

A ticket's dependencies are stated in prose, in its "Blocked by" section, and
the person who names a ticket reads them. Only a walkthrough ticket still
carries a `kit-blocked-by` line, naming its slices, because a slice's PR looks
it up there.

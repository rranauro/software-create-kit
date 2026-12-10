# An unattended sweep reclaims only finished work

Superseded by [ADR 0020](0020-a-ticket-is-led-to-its-pr-and-a-person-reclaims.md): nothing in the kit sweeps worktrees on its own any more,
so no sweep asks whether a worktree's work is finished. A person reclaims a
worktree they name, or confirms a sweep's verdicts. It is kept for the
reasoning, not as a rule.

`/build:ship-ticket` sweeps the kit's own worktrees before every pass, with
nobody watching, while other passes may be working in theirs. A worktree a live
pass is writing in holds no uncommitted work between commits, so a sweep that
reclaims any free worktree takes it out from under its owner. Every pass then
has to fence its worktree off, and the fence has to answer "is anybody writing
here now?", which nothing can observe.

We decided an unattended sweep reclaims a kit worktree only once its work is
finished: its own merged or closed PR — the one whose head is its branch —
accounts for the branch's tip. ADR 0002 makes the same check before deleting
the branch, but takes any PR: GitHub also lists the PR that brought a commit to
the default branch, and a fresh ticket worktree sits at exactly that commit, so
for the worktree only its own PR counts. A worktree with no PR of its own, or an
open one, is a ticket in flight or one stopped or abandoned. The sweep cannot
tell those apart, so it touches neither and reports each, with its branch and
why it was left. A `git worktree lock` still holds in every mode, as a person's
say-so. A named target, or a sweep a person confirms, reclaims any free
worktree, since a person is deciding there.

## Considered Options

**A lease on the worktree.** What this replaces: a pass locked its worktree
with a stamped reason, `build:ship #<n> since <timestamp> awake <reading>`, and
the sweep expired it after twelve hours. Rejected because it guessed at the
unobservable "nobody is writing now" with a timer. A live pass's waits are
bounded in process time while the wall clock runs through sleep, so the window
had to be counted on a clock that stops in sleep, with rules for readings taken
before a reboot and for clocks that count from process start. Every command
that wrote in a worktree had to take and release it. It also left a gap after
a pass's review round, where a walkthrough works in the same worktree, so
`kit-hold` on an open PR became a second fence, and `worktree-server.sh` read
the lease to tell which pass booted a server.

**Age thresholds** on a clean worktree's last commit or last touch. Rejected
for the same reason: idle and dead look the same from outside, and a threshold
long enough for a slept-through review round leaves dead worktrees for most of a
day anyway.

## Consequences

A stopped or abandoned ticket's worktree no longer clears itself. It
accumulates, and every sweep reports it, until a person reclaims it with
`/build:worktree-reclaim <branch>` or resumes the ticket by number.
`build:startable-tickets` skips a ticket a live worktree names, so a sweep does
not reselect it in the meantime. A detached worktree, such as
`review:stakes-reviewer`'s proof checkout, has no PR to finish it: the run that
made it removes it, and one a dead run left is reported the same way.

Nothing locks a worktree a pass is working in, so a ticket named by number while
another pass works it is no longer refused by a lock. `/build:ship-ticket`'s
`already-carried` check still refuses it once an open PR is linked to it, and
before that, `build:start-ticket`'s resume of the ticket's existing worktree is
what stands in the way.

`worktree-server.sh` marks a server a pass booted in the worktree's git
directory, and a pass drops any mark as it takes the worktree up, so its stop
never stops a server an earlier pass left.

One narrow window is accepted: a branch resumed while its tip is still on its
own closed PR reads as finished, and an unattended sweep may reclaim its
worktree until the pass's first new commit moves the tip.

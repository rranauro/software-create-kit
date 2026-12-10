# The sweep reaches only what the kit made

Superseded by [ADR 0020](0020-a-ticket-is-led-to-its-pr-and-a-person-reclaims.md): nothing in the kit sweeps worktrees on its own any more,
so there is no unattended sweep to confine, and no marker. A person reclaims a
worktree they name, or confirms a sweep's verdicts. It is kept for the
reasoning, not as a rule.

`/build:ship-ticket` sweeps a project's worktrees before every pass, with nobody
watching. A project may have its own worktree policy, a person their own
worktrees, and Claude Code its own agent and session worktrees beside the
kit's. An unattended sweep that acts on those overrides a policy the kit never
saw, however safe each removal is on its own.

We decided the kit recognises its own by a marker it writes when it creates a
worktree: a `kit-created` file in the worktree's admin directory, and
`branch.<name>.kitCreated` in the repository's config so the branch it leaves
behind is still recognised. `worktree-reclaim.sh --mark` writes it, called by
every kit step that creates a worktree. A worktree's own marker decides; the
branch record counts only for a branch no worktree has checked out. An
unattended sweep reports anything unmarked as skipped and touches none of it,
husks under a shared worktree root included. A named target, or a sweep a
person confirms, reaches anything.

## Considered Options

**Branch-name patterns** — `<issue>-…` and `pr-<n>-review`. Rejected: a
person's own branch named for an issue matches, and a project's tooling may
name its branches the same way. A pattern guesses at who made a branch; a
marker records it.

**Path** — everything under `.claude/worktrees/`. Rejected: the fallback layout
shares that directory with Claude Code's own worktrees, and a project-defined
layout puts the kit's worktrees wherever the project's create command does.

**A kit lease.** Rejected: a pass leases worktrees it did not make —
`/build:resolve-conflict` on a person's PR branch, `/build:walkthrough` on the
branch it walks — and a lease left by a killed pass outlives the pass.

## Consequences

A kit worktree made before the marker existed is unmarked, so an unattended
sweep skips it, reporting it each time, until a person reclaims it with
`/build:worktree-reclaim` — naming it, or confirming an attended sweep. The same
holds for one a kit step made without marking it.
A project that wants no unattended sweep at all says so with `reclaim: no` in
`## Worktrees`.

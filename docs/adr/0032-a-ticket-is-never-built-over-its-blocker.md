# A ticket is never built over its blocker

`build:start-ticket` stops a ticket before it makes a worktree when the ticket
has a native GitHub blocker that is open, or closed as anything but completed,
and when it carries both `ready-for-human` and `user-experience`, the
walkthrough ticket's pair. The stop names each blocker, or points the person to
`/build:walk-ticket`. A person present cannot tell the run to go past either:
the blocker closing as completed, or its link removed, is what clears the
first; the second is never the run's.

## Considered Options

**Let a person present override it, as `kit-blocked` allows.** Rejected:
`kit-blocked` stands for the world, which a person may know is ready when no
label says so. An unmerged sibling slice is code that is not on the base: a run
built over it either finds that code missing or writes it again, and the two
PRs conflict. No statement in the session puts the code there.

**Read the prose "Blocked by" section.** Rejected: a bare `#123` appears in
ordinary issue text, so prose cannot be parsed without guessing, and the native
link is what a person removes to say the ticket no longer waits. The prose stays
for a person to read.

## Consequences

A lookup of the links that fails stops the ticket too, since a blocker the run
could not see is not cleared; on a host without GitHub's issue dependencies,
every run stops there. A set's order is only enforced where its native links are
written.

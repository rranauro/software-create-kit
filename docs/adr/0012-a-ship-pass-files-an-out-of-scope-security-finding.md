# A ship pass files an out-of-scope security finding as a ticket

Superseded by [ADR 0025](0025-answering-review-comments-leaves-the-kit.md):
the kit no longer ships the review round that filed these tickets, and nothing
that answers review comments files an issue. It is kept for the reasoning, not
as a rule.

Partly superseded: the kit no longer ships the unattended grant or the runner
the reasoning below names. The decision stands, and with no kit grant at all
the filing bar in the review round is the whole of the boundary. Whether
`gh issue create` runs is the session's own permissions' to decide. Partly
superseded too by [ADR 0020](0020-a-ticket-is-led-to-its-pr-and-a-person-reclaims.md): the round files the ticket with its kind label alone, no
`ready-for-agent` and no marker, since nothing sweeps the tracker for it.

A ship pass may create issues. The review round files an out-of-scope finding
that has a security or privacy implication as a `ready-for-agent` ticket with an
empty `kit-blocked-by` marker, unless an open issue already covers it, and drops
every other out-of-scope finding with a line in its summary. None goes to the
observation store.

The grant no longer separates filing from shipping, so the filing bar in the
review round is the boundary that remains. A filed ticket can be shipped with
nobody watching, and its own review round can file the next one; a bar any
looser than "someone can read, change or reach what they should not, or data
about a person leaves where it should be held" turns that into a loop spending
tokens no person chose to spend. That is the reason to keep the bar where it
is, rather than the grant.

This supersedes ADR 0008's rule that filing stays out of ship passes, for this
one case, and ADR 0009's rule that a filed ticket carries no `ready-for-agent`
and no marker, for the tickets the round files. It narrows `build:startable-tickets`'
*Never write what you read* the same way: the round writes the label and the
empty marker only onto a ticket it creates.

## Considered Options

**Keep the deny, and have the runner file a drafted ticket after the pass.**
The round would record the finding and `ship-startable.sh --observations` would
file it through its own narrow grant, as it files any other record. Rejected:
that runner is not a reliable enough engine for a security finding to depend
on. A finding that waits on a runner nobody started is a finding nobody acts on.

**File through a script wrapping the search and the create.** Rejected: the
part that matters is judging whether an open issue already covers the finding,
which a script cannot do, and the rest is one `gh` call.

**Label the ticket but leave the marker off.** Rejected: `build:startable-tickets`
takes no ticket without a marker, so the label would make the ticket look
startable while no sweep ever took it.

## Consequences

Every phase of every unattended ship pass can now create an issue, not only the
review round. What keeps a pass from filing elsewhere is the prompt files, which
name `gh issue create` only in the review round.

A consuming project whose own grant still denies `gh issue create` gets the
drafted ticket in the round's summary, under a line saying it was not filed.

A filed ticket is visible to everyone who can read the tracker, so on a public
repository the finding is public as soon as the round files it.

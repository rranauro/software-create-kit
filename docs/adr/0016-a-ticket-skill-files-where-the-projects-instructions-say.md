# A ticket skill files where the project's instructions say

Partly superseded: the kit no longer ships `/build:triage`, so the offer
`build:ticket-pipeline` makes once a set is filed is to launch the `designer`
agent on each ticket — since [ADR 0022](0022-design-is-one-unattended-pass.md),
which retired `/build:design` — and the
fields it adds include each ticket's kind. Since [ADR 0020](0020-a-ticket-is-led-to-its-pr-and-a-person-reclaims.md) those fields are the
kind alone, with a walkthrough ticket's labels and slice line, and nothing in
the kit reads a backlog. The decision stands.

`writing-tickets` and `to-tickets` ship in the portable `plan` plugin and
file into whatever tracker the project declares in the instruction files it
already keeps — `AGENTS.md`, `CLAUDE.md`, a per-developer `CLAUDE.local.md` —
as a `## Tickets` section, a `tickets:` line or a sentence. With none declared
there, an installed skill for the project's own workflow may name its tracker.
With neither, nothing is filed: the tickets are given as text, with each one's
blockers named, and no tracker is guessed.

## Considered Options

**Hard-code `gh`, as the kit's copies did.** Rejected: a project without
GitHub could never file, and a skill that installs outside the kit would end in
a command that fails or files into the wrong place.

**A setup command that writes the tracker into a config file, as upstream's
`/setup-matt-pocock-skills` does.** Rejected: it adds a second artifact and a
step a person has to know to run, when the instruction files are already read
at the start of every session and are where a project states its other rules.

## Consequences

The kit supplies GitHub as its tracker and adds its pipeline's fields on top —
the routing labels, the `kit-blocked-by` marker, the walkthrough ticket and the
triage offer — in `build:ticket-pipeline`, which runs beside the ticket skills
and never on its own. A project that declares another tracker files there, and
`/build:ship-ticket`, which reads GitHub issues, finds nothing it files.

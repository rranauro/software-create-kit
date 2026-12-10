# A portable skill reaches its companions by what they do

Partly superseded by [ADR 0027](0027-the-planning-skills-install-as-one-plugin.md):
grilling, asking-a-human, domain-modeling and the ticket skills now ship in
`architect`'s own plugin, `plan`, since the kit ships no second copy of them. The
decision stands for every companion outside that plugin.

`architect` ships as an Agent Skill in the `plan` plugin, installable without the
kit and into agents other than Claude Code. It names no other plugin's piece.
Each companion — settling a term, judging object shape, scanning an area,
pressure-testing a direction, drafting a ticket, cutting a set, designing the
how — is described by what it does, used when the session has a skill that
does it, and done in place when it has none. When several fit, the project's
own instructions break the tie.

## Considered Options

**Name each companion by its `build:` name, as the kit's own prompts do.**
Rejected: outside the kit the name resolves to nothing, and a call to a missing
skill returns `Unknown skill` and stalls the session unless the prompt says what
to do instead. It also passes over a project's own skill for the same job.

**Bundle the companions into the `architect` plugin.** Rejected: it would ship a
second copy of grilling, domain-modeling and the ticket skills beside the kit's,
and two near-twin descriptions stop either one reliably winning. A project that
has its own would get ours competing with it.

## Consequences

Which skill runs a step depends on the session, not on the prompt, so a project
can supply its own. `scripts/lint.sh` fails a plugin that names a piece of a
plugin it does not declare as a dependency, which is what keeps `plan`
free of `build:` names. A portable plugin's skills may name their own siblings as
`<plugin>:<skill>`, since they install together, provided each says that outside
Claude Code the sibling is the skill installed as `<skill>`; naming another
plugin's piece stays forbidden.

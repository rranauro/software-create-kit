# The planning skills install as one plugin

Planning — thinking a topic through with a person, pressure-testing it,
settling its terms, and ending in lean tickets — is one phase, so its skills
ship in one plugin, `plan`: `architect`, `grilling`, `asking-a-human`,
`domain-modeling`, `writing-tickets` and `to-tickets`. It needs no GitHub
workflow and installs without the kit; the kit declares it as a dependency.
Each skill is named `plan:<skill>`, and the problem conversation is
`/plan:architect`.

This lifts ADR 0015's rejection of bundling the companions with `architect`.
That rejection rested on shipping a second copy of each beside the kit's; the
kit ships no copies of them, so the reason no longer holds. ADR 0015's decision
stands for every companion outside `plan`.

## Considered Options

**Three small plugins under a shared category.** Keep the problem
conversation, the skills that ask a person questions and the ticket skills
apart, grouped by a marketplace category. Rejected: cherry-picking among them
gains little, since the ticket skills need the questioning ones and the problem
conversation ends in tickets, so nobody installs one without the others. It
costs a person three installs, and a category names no phase.

## Consequences

The marketplace's plugins read as phases a person installs whole or picks
from. The skills inside `plan` may name each other as `plan:<skill>`, as ADR
0015 allows siblings, and still name no piece of another plugin.

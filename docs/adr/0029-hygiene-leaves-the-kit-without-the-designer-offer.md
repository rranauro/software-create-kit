# Hygiene leaves the kit without the designer offer

The periodic codebase scan, `improve-codebase-architecture`, is the hygiene
phase ADR 0028 split the kit into, and it ships as its own plugin, `hygiene`.
It declares `core` and `plan` as its dependencies and nothing else: what it
reads about a project is `core`'s, and the skills it drafts, pressure-tests and
records with are `plan`'s. Where the kit is installed, the skill that adds the
kit's fields to a filed ticket is used if present, and nothing is lost without
it.

A run closes by naming each ticket it filed, by issue number in rank order, as
buildable by its number. It offers no design pass of its own, because building
a ticket already designs one that has no plan first, so an offer would only
move that step earlier.

## Considered Options

**Keep the designer offer.** The scan would go on offering to launch the
kit's `designer` agent on each child it filed. Rejected: an agent is launched
by name, and only from a plugin that ships it or one it declares, so `hygiene`
would have to declare the kit — the whole build pipeline — to make an offer
that building a ticket already covers.

## Consequences

`hygiene` installs without the kit and names no piece of it. A person who
wants a filed child designed builds it by its number, one ticket at a time, as
every other ticket is built.

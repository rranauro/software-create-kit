# A release is a git tag a user pins the marketplace to

With no `version` (ADR 0006), every merge to `main` reaches every install that
updates, a wholesale rewrite of a skill included. A user had no way to stay on
a set of skills they had tried and chosen, and move on when they decided to.

We decided a release is a git tag on a commit of `main`. A user adds the
marketplace pinned to it, `/plugin marketplace add
rranauro/software-create-kit#<tag>`. Every plugin entry is a relative path, so
the whole marketplace, dependencies included, comes from that one ref. A
refresh or an auto-update of a marketplace added with a ref follows "the latest
commit of that ref" (Claude Code docs, *CLI reference*, `plugin marketplace
update`), and a tag that is never moved has only one, so auto-update is safe to
leave on. Adding the marketplace without a ref still tracks `main` and receives
every merge.

Each release gets a GitHub release whose notes say what changed since the one
before, so a pinned user can decide whether to move. `docs/releasing.md` has
how a release is cut.

ADR 0006 still holds: no `version` in `plugin.json` or the marketplace entry,
and lint fails one. The commit at the tag is what the install reports.

## Considered Options

**A semver `version` in `plugin.json`, raised once per release.** Users would
see a number instead of a SHA, and it would not be bumped per PR, so parallel
passes would not collide over it. Rejected: a number pays for itself only where
one plugin declares a range of another's versions it works with, and plugins
shipped together from one ref never need that. It would bring back the freeze
ADR 0006 records, for every merge between releases on the `main` line, since an
install there would not move until the number did.

## Consequences

The README's recommended install line is a pinned one, and `main` is offered
for those who want every merge. Moving a pinned install to a newer release is
removing the marketplace and adding it at the new tag, which uninstalls its
plugins, so they are installed again. A tag is never moved or deleted once
published, because a pinned install would follow it.

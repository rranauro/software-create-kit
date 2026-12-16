# A set links its blockers natively

When the kit files a set on GitHub, each ticket gets a native "blocked by" link
to every issue its prose "Blocked by" section names, the walkthrough ticket
included. The prose stays, for people; the link is what a reader can take
without parsing text. A blocker no merge closes, marked `kit-blocked`, is not an
issue and gets no link. A link GitHub refuses is told to the person, naming both
issues.

The walkthrough ticket's `kit-blocked-by` marker stays as it is: a slice's PR
still finds its walkthrough ticket there, and no other ticket carries one.

This partly supersedes [ADR 0020](0020-a-ticket-is-led-to-its-pr-and-a-person-reclaims.md),
which stated a ticket's dependencies in prose alone, as its status line says.

## Considered Options

**Prose alone.** Rejected: a run that takes a set's tickets in order cannot
tell which gate which, because a bare `#123` turns up in ordinary issue text all
the time.

**A `kit-blocked-by` marker on every ticket.** Rejected: it would be a second,
kit-only record of what the tracker already models, which neither GitHub's own
views nor a person reading the issue would see, and one that drifts the moment
someone edits a link or the text by hand.

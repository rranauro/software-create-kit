# A scan child binds only what a build can pass

A ticket the architecture scan files binds only criteria an unattended build
can pass without a person's ruling: a guarded keep — every consumer of the code
the child changes still gets what it got before, and the existing tests on that
code keep every assertion they had — and process steps: re-counting what the
scan observed before designing, and writing into `GLOSSARY.md` any term the
scan recorded for that candidate. The counts that fired travel in the
ticket's body as what the scan observed, each by its codebase-design name, with
what it fired on and its number, and none of them binds. The `improve-codebase`
kind's acceptance is therefore behavior preserved, as `technical-debt`'s is; the
label records the scan as the ticket's source and the counts it carries.

## Considered Options

**Teach the ticket format a third kind of criterion no test can see: a shape
count on an `improve-codebase` ticket, checked against the counts a shape
review scores.** Rejected: a count is a property of the code's layout, which
the ticket format's own tests call a route rather than a fence; the kind would
have to be read from the ticket's label, where the format reads a criterion's
kind from its text alone; and the shape review that would score it takes no
part in judging a PR (ADR 0023).

## Consequences

An unattended build of a scan child freezes no test for a count and stops for
no ruling on one. The counts are checked by whoever reviews the PR against the
ticket's observed block. A change
that keeps every consumer whole but leaves a count standing passes its
criteria; catching it is the reviewer's, not the build's.

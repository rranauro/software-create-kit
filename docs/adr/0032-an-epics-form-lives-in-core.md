# An epic's form lives in core

Every set of tickets the kit cuts gets one epic, and every epic takes one form:
the idea the set was cut from, then its children as bare `#n` references under
`## Children`, labelled `epic` where the project has the label. That form is a
skill in `core`, `epic`, so the build pipeline's sets and the hygiene scan's
both file to it, and a reader finds any epic's children the same way. Each filer
keeps what is its own — the pipeline orders a set's children by dependency, the
scan by rank and adds its scope line and ranking.

## Considered Options

**The build plugin's `ticket-pipeline` owns the form, and the scan defers to
it.** Rejected: the scan ships in `hygiene`, which declares only `core` and
`plan` and installs without the build pipeline (ADR 0029). To defer to a piece
of `build`, `hygiene` would have to declare it, and where it did not the scan
would fall back on a form of its own — two forms again.

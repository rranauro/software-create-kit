# An unattended pass defers a question to review

Superseded by [ADR 0021](0021-a-kit-piece-has-one-behaviour.md): there is no unattended mode, and no pass defers a
question to review. A choice no rule settles is taken as the plan and criteria
lean and recorded on the issue's assumptions record.

Partly superseded: the kit no longer ships `/build:triage`. Routing is applied
when a ticket is filed (`build:ticket-pipeline`), still to every ticket routed to
an agent. Partly superseded by [ADR 0020](0020-a-ticket-is-led-to-its-pr-and-a-person-reclaims.md): no routing labels are applied, no sweep
reads a stop's mark, and no pass holds a PR for a deferred question; a stop is
recorded as `build:stop-ticket` says. That an unattended
pass records the question and finishes rather than stopping still stands.

An unattended pass that meets a question no rule settles, with work it can
still finish, takes the option the plan and criteria lean to, records the
question with its options and the one it took, finishes, and opens its PR held
with the question on it. Only a pass that cannot finish stops. After its PR
exists a stop is a comment on the PR, since the open PR already keeps every
sweep off the ticket. Before, it is a marked comment on the issue, plus
whatever mark the project declares for a stopped ticket. The kit no longer
ships a skill that stops every unattended question the same way. This
supersedes ADR 0001's acceptance of a stop per ticket; triage still labels
every ticket it routes to an agent.

## Considered Options

**Keep stopping by default, as ADR 0001 accepted.** Rejected: a stop throws away
the pass's momentum and context, and its question waits on the issue until
someone notices, when most such questions are answered as well at review with
the work done. The per-ticket cost 0001 judged acceptable turned out to be the
largest drain in an unattended run.

**One stop shape the kit fixes for every project — a label it applies.**
Rejected: how a stop is marked is the project's business, and a fixed label
fails silently where the project has none. A project declares its mark through
its own rules, and the comment alone is the record where it declares none.

## Consequences

A decision the pass derived can reach a PR that a person then reverses. That
cost is paid at review, with the work already done, rather than as a stopped
ticket and a later pass rebuilding the context. Every deferral is still written
down and holds the PR, so none is decided silently.

The kit no longer fixes how a stop is marked: a sweep reads the project's
declared mark, or the stop's comment where there is none.

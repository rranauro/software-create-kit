# Design is one unattended pass

The `designer` agent is the kit's one design pass. Handed an issue number and a
checkout, it grounds in the code, compares approaches, grills its choice,
stores the plan on the issue and records every choice it made without a person
on the issue's assumptions record. `build:start-ticket` launches it on a ticket
with no stored plan, and a flow that just filed tickets offers to launch it on
each, one at a time. The kit no longer ships `/build:design`, the
`design-grounding` agent only it launched, or the `brief` artifact only it
wrote.

The stops only `/build:design` had move into the designer: an issue the project's
rules say not to build, a ticket unbuildable as written, a blocker no merge will
close, a migration needing production reconciled. Retiring the command drops
none of them.

This overturns part of ADRs 0016 and 0021, as each one's status line says.

## Considered Options

**Keep an attended `/build:design` beside the designer: a person runs the
command and argues the plan out, and the designer covers the tickets nobody
designed first.** Rejected: it is two copies of the design pass, each with its
own grounding, comparison and grilling, and the plan a ticket got depended on
which copy ran. A kit piece has one behaviour (ADR 0021); a person present is a
way to steer the one pass, not a reason for a second.

## Consequences

A person who wants to argue a plan grills the stored plan with
`plan:grilling`, or steers the designer while it runs. Nothing argues with
them before the plan is stored.

The issue body's bar — testable criteria and an out-of-scope section — is set
when the ticket is filed, by `plan:writing-tickets`; the designer stops on a
body without it rather than bringing it there.

`kit-hold` on an issue is a person's label, put on by hand; no design pass asks
for it.

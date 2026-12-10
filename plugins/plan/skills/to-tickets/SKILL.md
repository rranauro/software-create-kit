---
name: to-tickets
description: Break a plan, spec, or the current conversation into a set of tracer-bullet tickets, each declaring its blocking edges, published to the configured tracker — edges as text in one file per ticket locally, or native blocking links on a real tracker.
license: MIT — Copyright (c) 2026 Matt Pocock (LICENSE); changes Copyright (c) 2026 Ron Ranauro, https://github.com/rranauro/software-create-kit
---

# To Tickets

Break a plan, spec, or conversation into a set of **tickets** — tracer-bullet vertical slices, each declaring the tickets that **block** it.

The tickets go to the tracker the project declares; with none declared, nothing is published and the approved set is given as text. (Local change — see *Where the tickets go*.)

## Process

### 1. Gather context

Work from whatever is already in the conversation context. If the user passes a reference (a spec path, an issue number or URL) as an argument, fetch it and read its full body and comments.

### 2. Explore the codebase (optional)

If you have not already explored the codebase, do so to understand the current state of the code. Ticket titles and descriptions should use the project's domain glossary vocabulary, and respect ADRs in the area you're touching.

Look for opportunities to prefactor the code to make the implementation easier. "Make the change easy, then make the easy change."

### 3. Draft vertical slices

Break the work into **tracer bullet** tickets.

<vertical-slice-rules>

- Each slice cuts a narrow but COMPLETE path through every layer (schema, API, UI, tests) — vertical, NOT a horizontal slice of one layer
- A completed slice is demoable or verifiable on its own
- Each slice is sized to fit in a single fresh context window
- Any prefactoring should be done first

</vertical-slice-rules>

Give each ticket its **blocking edges** — the other tickets that must complete before it can start. A ticket with no blockers can start immediately.

**Wide refactors are the exception to vertical slicing.** A **wide refactor** is one mechanical change — rename a column, retype a shared symbol — whose **blast radius** fans across the whole codebase, so a single edit breaks thousands of call sites at once and no vertical slice can land green. Don't force it into a tracer bullet; sequence it as **expand–contract**. First expand: add the new form beside the old so nothing breaks. Then migrate the call sites over in batches sized by blast radius (per package, per directory), each batch its own ticket blocked by the expand, keeping CI green batch to batch because the old form still exists. Finally contract: delete the old form once no caller remains, in a ticket blocked by every migrate batch. When even the batches can't stay green alone, keep the sequence but let them share an integration branch that all block a final integrate-and-verify ticket — green is promised only there.

### 4. Quiz the user

Present the proposed breakdown as a numbered list. For each ticket, show:

- **Title**: short descriptive name
- **Blocked by**: which other tickets (if any) must complete first
- **What it delivers**: the end-to-end behaviour this ticket makes work

Ask the user:

- Does the granularity feel right? (too coarse / too fine)
- Are the blocking edges correct — does each ticket only depend on tickets that genuinely gate it?
- Should any tickets be merged or split further?

Iterate until the user approves the breakdown.

### 5. Publish the tickets to the configured tracker

Publish the approved tickets. **How** depends on the tracker the project declares (local change — see *Where the tickets go*) — the tickets are the same either way, only the shape of the blocking edges changes:

- **Local files** (the declared tracker is a directory) → write one file per ticket under that directory, at `<feature-slug>/<NN>-<slug>.md`, numbered from `01` in dependency order (blockers first). Each file's "Blocked by" lists the numbers/titles it depends on. Use the per-ticket file template below — one ticket per file, never a single combined file.
- **A real issue tracker (GitHub, Linear, …)** → publish one issue per ticket in dependency order (blockers first) so each ticket's blocking edges can reference real identifiers. Use the platform's native blocking / sub-issue relationship where it has one; otherwise set each ticket's "Blocked by" to the blocking issues. Labels and any other fields are the project's to add. (Local change — see *A workflow's own additions*.)

Work the **frontier**: any ticket whose blockers are all done. For a purely linear chain that means top to bottom.

Do NOT close or modify any parent issue.

<!-- FORK: everything below this marker is local. Keep it when porting upstream changes. -->

### Where the tickets go

A skill for drafting a single ticket, if the session has one, owns where
tickets go: read the tracker the way it does. Without one, read the project's
instruction files — `AGENTS.md`, `CLAUDE.md` and a per-developer
`CLAUDE.local.md`, at the repository root and in the sub-project the work is in.
A `## Tickets` section, or a line such as `tickets: GitHub issues on owner/repo`
or `tickets: docs/tickets/`, names the tracker; so does a sentence saying where
tickets are filed. The file nearer the work wins, and at one level a
per-developer file wins over a shared one. With none named there, an installed
skill for the project's own workflow may name the tracker it files into.

**With no tracker declared, publish nothing.** Give the approved set as text,
in dependency order, each ticket with its **Blocked by** named, and say where it
would go once the project's instructions declare a tracker. Never guess one.

### A workflow's own additions

A project's workflow may add to a filed set: a field in the breakdown, labels,
a machine-readable blocker line, an extra ticket, a follow-up offer. If the
project's instructions, or an installed skill for the project's workflow, add
any, read them before step 4 and follow them through step 5. Look for such a
skill among the installed skills' descriptions before showing the breakdown,
not only in the instructions: a set filed without its workflow's fields is
filed where that workflow never finds it. Everything this skill writes still
goes on each ticket.

### 3b. Write each slice's criteria by the ticket format

Step 3 drafts the slices; their acceptance criteria are written by a skill for
drafting a single ticket, if the session has one — run it before writing the
first, so each names its consumer and its observable surface. Without one, write
each criterion with a consumer as its subject, saying what it observes and
where. A breakdown is where most plans an agent builds from start, and the agent that
picks a slice up reads its criteria and nothing that was said here.

### 5b. Give every ticket a scope boundary

Add an **Out of scope** section to each issue, alongside the acceptance criteria.

Whoever plans the implementation can take a ticket as its brief only when it
carries *both* testable acceptance criteria and stated scope boundaries.
Criteria alone do not qualify it. A ticket missing the boundary sends whoever
picks it up back to a person for a decision this session already made.

It also does the job the section is named for: an agent implementing a narrow slice will otherwise fix adjacent things it notices, and the review round is a poor place to discover that.

<local-ticket-template>

# <NN> — <Ticket title>

**What to build:** the end-to-end behaviour this ticket makes work, from the user's perspective — not a layer-by-layer implementation list.

**Blocked by:** the numbers/titles of the tickets that gate this one, or "None — can start immediately".

**Status:** ready-for-agent

- [ ] Acceptance criterion 1
- [ ] Acceptance criterion 2

</local-ticket-template>

<issue-template>

## Parent

A reference to the parent issue on the tracker (if the source was an existing issue, otherwise omit this section).

## What to build

The end-to-end behaviour this ticket makes work, from the user's perspective — not layer-by-layer implementation.

## Acceptance criteria

Each names its consumer and where that consumer observes the outcome. (Local addition — see 3b.)

- [ ] Criterion 1
- [ ] Criterion 2

## Out of scope

- What this ticket deliberately does not change, especially adjacent problems an implementer will notice and want to fix. (Local addition — see 5b.)

## Blocked by

- A reference to each blocking ticket, or "None — can start immediately".

</issue-template>

In either form, avoid specific file paths or code snippets — they go stale fast. Exception: if a prototype produced a snippet that encodes a decision more precisely than prose can (state machine, reducer, schema, type shape), inline it and note briefly that it came from a prototype. Trim to the decision-rich parts — not a working demo, just the important bits.

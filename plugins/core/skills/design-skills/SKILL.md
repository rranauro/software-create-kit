---
name: design-skills
description: Resolve which skill or agent a project configures for a design role the kit consults — placement, codebase design or load-bearing tests — from the project's `## Design skills` section, and what a reader does when none is configured. Use whenever a command, skill or agent needs one of those roles, before it consults one. Not itself a design or review step.
license: MIT — Copyright (c) 2026 Ron Ranauro, https://github.com/rranauro/software-create-kit
---

# Design Skills

Which skills a design or a review consults is the project's choice, not the
kit's. A Rails codebase wants Rails placement advice; a TypeScript one does not.
So no kit prompt names the skill it consults for a design question. It names the
**role** — the question being asked — and asks here which skill or agent the
project has put in it.

**This is shared mechanism, not an entry point.** It owns the section, its
format and the roles. What a reader does with the answer — which check it runs,
when, and what it writes — belongs to the reader.

## The section

Look for a `## Design skills` section in the project's rules — load, through the Skill tool, the skill that
finds what a project's rules say:

```markdown
## Design skills
- placement: `<skill or agent>`
- codebase design: `<skill or agent>`
- load-bearing tests: `<skill or agent>`
```

Each value is the name of a skill or an agent the session has — a plugin's,
written with its namespace, or the project's own. A worked example, naming this
marketplace's Rails skills for all three roles, is in the README of the kit's
`rails` plugin.

## The roles

| Role | The question it answers | What a reader may cite from it |
|---|---|---|
| `placement` | Where behavior belongs, and whether the app already derives the answer. | Its checks: where the behavior lives; what the system already knows, which includes whether something already yields the value; who produces it and who consumes it. The form it hands a proposal back in, signatures included. |
| `codebase design` | The axis object shape is judged on. | The properties of a well-shaped object; the counts that fire when one is missing; the moves a finding can call for; the gate a finding must pass; what is not a finding, front-end exclusions included; how a before and after are shown at the call site; and its vocabulary. |
| `load-bearing tests` | Whether breaking the code one test covers would break the test. | What a load-bearing test looks like, the categories that convict a deletion candidate, and what is not a finding. |

A reader cites a part by what it is — "the counts the codebase-design skill
defines", "the placement skill's check of whether the app already derives it" —
never by a section number, since the numbering is the configured skill's own.

## What a reader does

**Resolve the roles once per pass, from the single rules read, and reuse them.**

- **A role names a skill** → invoke it through the Skill tool and apply it as
  the reader says.
- **A role names an agent** → launch it with the reader's question and the
  material the reader would have read; its answer stands where the skill's
  would. An agent the reader cannot launch from where it runs — it is itself a
  subagent, say — counts as a name that does not resolve.
- **The role is absent, or the section is** → no skill. Apply your own judgment
  to the same question, and say so where the step reports: `<role>: none
  configured, own judgment`. Never reach for a skill the project did not name
  because it looks like it fits the role.
- **The name does not resolve in this session** → say so where the step
  reports, and use your own judgment as above. Do not stop: a missing design
  skill weakens one judgment, it does not make the work wrong.
- **The configured skill has no part a reader cites** — no gate, no moves →
  use your own judgment for that part, and say so the same way.

**Own judgment asks the same question and keeps the reader's mechanism.** A
check that runs on every approach still runs; a gate the reader states in its
own words still applies; a finding still names what it counted. What changes is
that the reader writes the property, count or category in its own words, since
no skill defines it.

## A reader judging a pull request

**A reader judging a pull request, or a diff between two refs, reads the
`## Design skills` section from the base branch, and any project skill it
names too,** as the project's rules read a section and a skill taken from the
base branch: through its base-branch read, never the worktree's copy, and a
project skill followed as instructions rather than loaded by name. So a pull
request cannot choose the axis it is judged on, by editing the section or the
skill it names.

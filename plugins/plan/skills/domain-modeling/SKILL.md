---
name: domain-modeling
description: Build and sharpen a project's domain model. Use when discussing codebase terminology, writing or editing a GLOSSARY.md, or recording or editing an ADR.
license: MIT — Copyright (c) 2026 Matt Pocock (LICENSE); changes Copyright (c) 2026 Ron Ranauro, https://github.com/rranauro/software-create-kit
---

# Domain Modeling

Actively build and sharpen the project's domain model as you design. This is the *active* discipline: challenging terms, inventing edge-case scenarios, and writing the glossary and decisions down the moment they crystallise. (Merely *reading* `GLOSSARY.md` for vocabulary is not this skill: that's a one-line habit any skill can do. This skill is for when you're changing the model, not just consuming it.)

It is reached at the points where the model actually changes: a conversation
exploring a problem, when the topic turns on what a thing *is* rather than how
it works; a design pass once a choice is confirmed, for the concept it names and
the alternatives it rejected; an architecture scan, for the same two artifacts
it leaves behind; or a person asking for it directly. It never runs on its own
during unrelated work — a session touching the code is not a session changing
the model.

## File structure

Most repos have a single context:

```
/
├── GLOSSARY.md
├── docs/
│   └── adr/
│       ├── 0001-event-sourced-orders.md
│       └── 0002-postgres-for-write-model.md
└── src/
```

If a `GLOSSARY-MAP.md` exists at the root, the repo has multiple contexts. The map points to where each one lives:

```
/
├── GLOSSARY-MAP.md
├── docs/
│   └── adr/                          ← system-wide decisions
├── src/
│   ├── ordering/
│   │   ├── GLOSSARY.md
│   │   └── docs/adr/                 ← context-specific decisions
│   └── billing/
│       ├── GLOSSARY.md
│       └── docs/adr/
```

Create files lazily: only when you have something to write. If no `GLOSSARY.md` exists, create one when the first term is resolved. If no `docs/adr/` exists, create it when the first ADR is needed.

**Those are the defaults, not fixed paths.** Every single-context `GLOSSARY.md` and
top-level `docs/adr/` in this skill and its two formats means the glossary and
ADR locations found here — read, create and number them there:

- **The project's own instructions name them.** Read its instruction files —
  `AGENTS.md`, `CLAUDE.md` and a per-developer `CLAUDE.local.md` — at the
  repository root and in the sub-project the work is in, whether or not the
  session loaded them, for where the glossary and the ADR directory live. A
  line such as `glossary: docs/GLOSSARY.md` or `adr: docs/decisions` names one;
  so does a sentence saying where they are kept. Where two name different
  locations, the file nearer the work wins, and at one level a per-developer
  file wins over a shared one; take a gitignored per-developer file from the
  main checkout, never a worktree, where it does not exist.
- **A path is relative to the repository root**, whichever file named it. An
  absolute one is ignored, and say so: the glossary and the ADRs are tracked
  content whose edits ship in the change that settles them, and a file outside
  the checkout ships in none.
- **With none named**, they are `GLOSSARY.md` and `docs/adr/` at the root —
  except that a `CONTEXT.md` at the root, with no `GLOSSARY.md` there, is the
  legacy glossary: read and write it there. Never rename it, and never create a
  `GLOSSARY.md` beside it: two glossaries drift apart.

A `GLOSSARY-MAP.md` layout is not covered; its contexts live where the map says.
A repo with a `CONTEXT-MAP.md` and no `GLOSSARY-MAP.md` keeps its legacy map and
per-context `CONTEXT.md` files — use them where they are, here and in
GLOSSARY-FORMAT's layout list.

## During the session

### Challenge against the glossary

When the user uses a term that conflicts with the existing language in `GLOSSARY.md`, call it out immediately. "Your glossary defines 'cancellation' as X, but you seem to mean Y. Which is it?"

### Sharpen fuzzy language

When the user uses vague or overloaded terms, propose a precise canonical term. "You're saying 'account': do you mean the Customer or the User? Those are different things."

### Discuss concrete scenarios

When domain relationships are being discussed, stress-test them with specific scenarios. Invent scenarios that probe edge cases and force the user to be precise about the boundaries between concepts.

### Cross-reference with code

When the user states how something works, check whether the code agrees. If you find a contradiction, surface it: "Your code cancels entire Orders, but you just said partial cancellation is possible. Which is right?"

### Update GLOSSARY.md inline

When a term is resolved, capture it right there. Don't batch these up: capture them as they happen. Use the format in [GLOSSARY-FORMAT.md](./GLOSSARY-FORMAT.md).

**Capture is not always a write.** Write the entry into `GLOSSARY.md` only in a
checkout whose branch will carry it to review with the work that settled it — a
ticket's worktree or branch. Anywhere else — the default branch, a branch for
unrelated work — record the settled wording verbatim in what your caller is
producing (a plan, a ticket, a summary) and leave the file alone; whoever does
that work writes the entry from it. Invoked directly, with no caller producing
anything, say the settled wording back and write it only where the person says.
An edit left in a checkout no change owns ships with nobody's review, and every
session that starts from that checkout inherits vocabulary nobody reviewed. The
same holds for an ADR.

Ask git which branch the checkout is on, once per session, rather than assuming;
a session is on the default branch far more often than on a branch for this
work.

`GLOSSARY.md` should be totally devoid of implementation details. Do not treat `GLOSSARY.md` as a spec, a scratch pad, or a repository for implementation decisions. It is a glossary and nothing else.

### Offer ADRs sparingly

Only offer to create an ADR when all three are true:

1. **Hard to reverse**: the cost of changing your mind later is meaningful
2. **Surprising without context**: a future reader will wonder "why did they do it this way?"
3. **The result of a real trade-off**: there were genuine alternatives and you picked one for specific reasons

If any of the three is missing, skip the ADR. Use the format in [ADR-FORMAT.md](./ADR-FORMAT.md).

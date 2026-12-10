# core

The readers of what a project says about how the kit runs there: which files
hold its rules and which one wins, its test, lint and security gates, where its
working files go, which design skills it configures, and where a ticket's plan,
walkthrough and assumptions record are stored. Every other phase of the kit
leans on it, so a project states each of these once.

## Install

```
/plugin install core@software-create-kit
```

It comes with `build`, `review` and `hygiene`. It needs nothing else.

## Commands you type

- `/core:setup` — print a proposed kit configuration for the project, filled from what the repo already states, and the commands to create the kit labels it lacks; writes nothing.

Everything else in it is loaded by the other plugins' pieces.

## What it reads in `CLAUDE.md`

- `## Design skills`, `## Working files`, `## Visual PR and review output`, and the project's label names and base branch, under any heading.
- The project's test, lint and security commands, from its rules, its manifest or CI.

## Working on the kit

[Editing the kit](../../docs/editing-the-kit.md) says which half of the payload
a restart applies to, and the rules for descriptions and model pins.
[Hooks](../../docs/hooks.md) says why a commit gate is a hook and not a command.
[Releasing](../../docs/releasing.md) says how to cut a release users can pin to.
The kit's decisions, each with the alternative it rejected, are recorded in
[docs/adr/](../../docs/adr/).

## Licence

MIT — see [LICENSE](../../LICENSE), and the plan plugin's
[Every piece names its author](../plan/README.md#every-piece-names-its-author).

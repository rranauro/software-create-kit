# The kit splits into phases, and core comes first

`kit` mixes three phases — build, review and hygiene — with the skills each of
them leans on. It splits into plugins a person installs whole or picks from, as
`plan` already is (ADR 0027): `core`, build, review and hygiene. `core` comes
first, because the others can only become separate plugins once what they all
read lives where each can declare it.

`core` ships the readers of what a project says about how the kit runs there —
`project-rules`, `project-gates`, `working-files` and `design-skills` — with the
scripts they run, and `ticket-artifacts`, where a ticket's plan, walkthrough
and assumptions record are stored and found again. `ticket-artifacts` is a
storage convention any phase writes to, not a step of the build pipeline:
hygiene's spec pruning stores its records the same way, and keeping the
convention in build would make hygiene depend on the whole pipeline. `core`
names no piece of another plugin; `kit` declares it as a dependency.

A plugin runs only scripts under its own root, so a script that prompts in two
plugins call ships as a byte-identical copy in each, and lint fails when the
copies differ.

## Considered Options

**One copy of a shared script, in `core`, reached by loading `core`'s skill.**
A caller in another plugin would load the skill that owns the script and let it
run its own copy. Rejected: it rewrites how every caller works in the middle of
a reorganisation that should move pieces without changing them, and it makes
each plugin's behaviour depend on the wording of another plugin's skill — a
change to that prose changes what the caller runs, with nothing in the caller's
diff to show it.

## Consequences

Each shared script is edited in every plugin that ships it, in the same change,
and its suite runs one copy while lint holds the others to it. The phases that
follow move out of `kit` with `core` already beneath them.

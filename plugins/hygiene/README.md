# hygiene

Periodic codebase upkeep: scan an area for misshapen objects and publish an
HTML report ranked strongest to weakest, and prune the spec suite one group at
a time, proving each candidate by mutation. Both file what they find as
tickets, each buildable by its number.

## Install

```
/plugin install hygiene@software-create-kit
```

Nothing installs it for you. It installs `core` and `plan` as its dependencies,
and needs GitHub (via `gh`).

## Commands you type

- `/hygiene:improve-codebase-architecture` — scan an area, rank what is misshapen, and file the strongest as tickets under an epic.
- `/hygiene:prune-specs [scope]` — from the main checkout on a clean tree, walk one group of the spec suite and file a prune and a rewrite ticket for what mutation proves; it deletes no spec itself.

## What it reads in `CLAUDE.md`

`## Design skills`, `## Working files`, `## Spec groups`.

## Vendored skills

The architecture scan is a fork of
[Matt Pocock's suite](https://github.com/mattpocock/skills), recorded as the
plan plugin's [Vendoring](../plan/README.md#vendoring) convention requires.

| Directory | Upstream | Recorded by |
|---|---|---|
| `improve-codebase-architecture` | mattpocock/skills `improve-codebase-architecture` | `UPSTREAM` |

| Forked as | From | What it supplies | What the fork changes |
|---|---|---|---|
| `hygiene:improve-codebase-architecture` | `improve-codebase-architecture` | The scan `/plan:architect` offers when the topic is "this area feels wrong" rather than a specific question, and the one thing that files an `improve-codebase` ticket. | Upstream's module/depth/seam vocabulary becomes the project's codebase-design skill's; "name the caller it costs" is a gate, paired with the candidate's reach, stated but never weighted; the report goes to the project's tmp directory, not `$TMPDIR`; its `Strong` band is filed as tickets under an epic, named in rank order. |

### Why the architecture scan is forked and not called

The upstream scan is built on the vocabulary of its `codebase-design` sibling —
module, interface, depth, seam, adapter — and looks for shallow modules,
extracted-for-testability functions, and leakage across seams. Against a Rails
codebase that combination reliably produces findings the project's conventions
positively require: inject the database, move behavior off the model so it tests
without one, treat a concern or a callback as a smell. There was also no way for
it to conclude a class was already fine.

The fork keeps everything that made it good — the hot-spot scoping, the visual
before/after report, the ADR and `GLOSSARY.md` side effects — and changes four
things:

- **The axis.** The codebase-design skill the project configures replaces
  `codebase-design` — for a Rails project, the `rails` plugin's
  `rails-codebase-design`: counts that either fire or don't, and an explicit
  list of what is *not* a finding, which is what stops the false positives above
  at the door.
- **The gate.** *Name the caller it costs, or the change it makes harder* is a
  discard condition, not a nice-to-have. A count is a lead; only the cost makes
  it a candidate.
- **Where the report lands.** The project's temporary directory, `./tmp` unless
  it declares another, ranked strongest to weakest — not a hashed `$TMPDIR`
  path that is unrecoverable the moment the scrollback is gone.
- **Where it stops.** At the report. Upstream walks straight from a picked
  candidate into a design conversation; here a picked candidate is filed as a
  ticket on approval, and its design is added when the ticket is built by its
  number, re-grounded in the code then. The survey has to be worth running for
  its own sake, because most runs end with someone reading it and getting on
  with something else.

`codebase-design` itself is not forked — a Rails project configures the `rails`
plugin's `rails-codebase-design`, written here rather than adopted, for the same
reasons.

The two suites compose rather than compete. The codebase-design skill asks
what shape an object should take; the placement skill asks *whose* the
behavior is; `plan:domain-modeling` asks what the thing is *called* and
whether the glossary already answers that. And go read the rest of his suite
regardless of whether you use this one.

## Licence

MIT — see [LICENSE](../../LICENSE). The vendored skill carries its upstream's
notice too, as the plan plugin's
[Every piece names its author](../plan/README.md#every-piece-names-its-author)
and [Vendoring](../plan/README.md#vendoring) describe.

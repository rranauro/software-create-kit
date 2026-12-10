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

## Licence

MIT — see [LICENSE](../../LICENSE).

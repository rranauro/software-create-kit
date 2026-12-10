# build

The ticket-to-PR pipeline: take one GitHub ticket, named by its number, to an
open PR in an isolated worktree, through the designer, implementer and verifier
agents, recording every assumption on the issue. Reviewing and merging the PR,
walking the branch in the running app, and reclaiming the worktree stay a
person's.

## Install

```
/plugin install build@software-create-kit
```

It installs `plan`, `core` and `review` as its dependencies. It needs GitHub
(via `gh`), git worktrees, and a test suite it can run one file at a time.

## Commands you type

- Ask Claude to build a ticket by its number — "let's build ticket 41".
- `/build:walk-ticket <n>` — walk a built branch, or a catch-all polish ticket, in the running app, one step at a time.
- `/build:new-pull-request` — commit leftover work by concern and open a PR wired to its issue.
- `/build:setup-worktrees` — print a proposed `## Worktrees` section for the project; writes nothing.
- `/build:worktree-reclaim [target]` — reclaim a worktree by branch, path or PR number, or sweep them all with your confirmation.

[Worktrees](../../docs/worktrees.md) walks through declaring a project's own
worktree recipe, links and server.

## What it reads in `CLAUDE.md`

`## Worktrees`, `## Stopped tickets`, `## Tickets`, `## Design skills`, `## Working files`.

## Licence

MIT — see [LICENSE](../../LICENSE).

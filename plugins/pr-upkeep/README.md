# pr-upkeep

Keep your own pull request moving: answer its review comments and push the
fixes, merge its base in when it conflicts, and arm auto-merge where the
project and repository allow. It names nothing outside itself.

## Install

```
/plugin install pr-upkeep@software-create-kit
```

Nothing installs it for you, and it needs GitHub (via `gh`). For an agent other
than Claude Code, the [`skills`](https://github.com/vercel-labs/skills) CLI
installs `respond` and `auto-merge`; `resolve-conflict` runs in Claude Code
only.

```
npx skills add rranauro/software-create-kit --skill respond --skill auto-merge
```

## Commands you type

- Ask Claude to address the review comments on your PR.
- `/pr-upkeep:resolve-conflict <pr>` — merge the base into a conflicted PR, resolving only mechanical conflicts; runs on Sonnet.
- Ask Claude to turn on auto-merge for your PR.

## What it reads in `CLAUDE.md`

`## Auto-merge`, `## Hold check`, `## Ship gate`.

## Licence

MIT — see [LICENSE](../../LICENSE), and the plan plugin's
[Every piece names its author](../plan/README.md#every-piece-names-its-author).

# review

Assess a pull request for its reviewer: two independent agents vote on whether
a person must look before it is approved, and the review gives the walkthrough
steps that settle each reason. On a colleague's PR it drafts questions for the
author and posts nothing until you say yes.

## Install

```
/plugin install review@software-create-kit
```

It comes with `build`, and installs without it too. It installs `core` as its
dependency, and needs GitHub (via `gh`).

## Commands you type

- Ask Claude to review a PR by its number — "review PR 12".

## What it reads in `CLAUDE.md`

`## Review sources`, `## Review triggers`, `## Visual PR and review output`, `## Working files`.

## Licence

MIT — see [LICENSE](../../LICENSE).

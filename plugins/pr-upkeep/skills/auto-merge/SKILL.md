---
name: auto-merge
description: Arm GitHub auto-merge on a pull request with the project's merge method, unless the project's instructions turn auto-merge off, the repository disallows it, or the PR is held with the `kit-hold` label — disarming a held PR that is already armed — and report whether auto-merge is on, as read back from the PR. Use when a person asks to arm, enable or turn on auto-merge for a PR, or to set a PR to merge once its checks pass, naming it by number or URL.
license: MIT — Copyright (c) 2026 Ron Ranauro, https://github.com/rranauro/software-create-kit
---

# Arm auto-merge

Arm auto-merge on the pull request the person named, where the project and the
repository allow it, and report what the PR then says.

Arming early is safe: GitHub merges an armed PR only once its required checks
pass and its required reviews are in, so arming before CI finishes or before a
review lands changes nothing about what the merge waits for.

It does only that. It never merges a PR directly, adds or removes a label,
changes a branch, or pushes.

## 1. Read the PR

The PR is the one the person named, by number or URL; with none, the current
branch's.

```
gh pr view <n> --json number,state,isDraft,labels,autoMergeRequest
```

- **Not open** → say so and stop.
- **A draft** → say so and stop: GitHub does not arm a draft, and marking it
  ready is the person's call.

## 2. A held PR

Read the project's instructions — `CLAUDE.md` and `AGENTS.md` at the
repository root and in the sub-project the PR's change is in, and a
`CLAUDE.local.md` beside either; where two speak, the nearer file wins, and at
the same level `CLAUDE.local.md`, then `CLAUDE.md`, then `AGENTS.md`. Steps 2
and 3 read their sections from them.

The hold is settled first, so a held PR that is already armed is disarmed
whatever step 3 would say about arming. A PR carrying `kit-hold` — in the
project's spelling, where its instructions rename the label — is one a person
has decided to hold. It may be armed, or left armed, only where the project's
instructions have a `## Hold check` section saying `- required`: there a
required check fails while the label is on, so the check is what holds the PR,
and removing the label is the whole release. Such a PR goes on to step 3 like
any other.

Anywhere else, a held PR is not armed. Where it is already armed
(`autoMergeRequest` is not null), disarm it:

```
gh pr merge <n> --disable-auto
```

A disarm that fails is reported, naming the error, since the PR then merges on
green. Then go to step 5 to read the PR back, and report it held: left
unarmed, disarmed, or the disarm failed.

## 3. May it be armed at all

Look for an `## Auto-merge` section in the project's instructions:

```markdown
## Auto-merge
- off
```

or `- method: merge` (`squash`, `merge` or `rebase`).

- **`- off`** → the project leaves every PR for a person to merge, held or
  not. Do not arm, and go to step 5.
- **`- method: <m>`** → `<method>` is `<m>`. Absent, `<method>` is the one the
  project's instructions state in their own words, else `squash`.

**Then ask the repository once:**

```
gh api repos/{owner}/{repo} --jq .allow_auto_merge
```

`false` → the repository does not allow auto-merge: do not arm, and go to
step 5. A token that cannot see the setting gets nothing back: go on, and treat
a later refusal saying auto-merge is not allowed the same way.

Neither outcome disarms a PR that is already armed: only a hold does (step 2).

## 4. Arm it

```
gh pr merge <n> --auto --<method>
```

A refusal is reported with GitHub's message, never worked around.

## 5. Report what the PR says

Read it back — arming is not evidence that it is on:

```
gh pr view <n> --json autoMergeRequest
```

> "PR #<n>: auto-merge <reads on, method <method> | reads off — <why>>."

Where step 2 or 3 kept it from arming, say why with the read-back: the PR is
held — left unarmed, disarmed, or the disarm failed — the project turns
auto-merge off, or the repository does not allow it.

---
name: resolve-conflict
model: sonnet
description: Bring a pull request's base into its branch by a merge commit, resolve only the mechanical conflicts, check the conflicted files with the tests that cover them, and push without force. Use only when a person runs `/pr-upkeep:resolve-conflict <pr>` on a PR stalled on a merge conflict.
disable-model-invocation: true
license: MIT — Copyright (c) 2026 Ron Ranauro, https://github.com/rranauro/software-create-kit
---

# Resolve a merge conflict

Unstick a pull request that has stalled on a merge conflict: bring the base into
its branch, resolve the conflict, check what the conflict touched, push, and run
the project's ship gate once, on the pushed resolution, where it declares one.

The PR is the one the person named, by number or URL; it is required. Run from
the repository's main checkout.

Its caller is a person carrying a stalled PR, and their invoking it is the
authorization.

**It asks nothing.** Where a step below says to stop on the PR, post a short
comment on the PR — `gh pr comment <n> --body '…'` — saying why it stopped and
what would clear it (a person's answer, where the step names nothing else), and
report the same to the person. Each such stop is a decision only a person can
make: which intent wins, whose work is in the worktree, what a pushed head
means. It never pushes past a question: it pushes a resolution only when every
conflict was mechanical and the check before the push passed or found nothing
to run. It never arms, disarms or merges a PR, and never adds or removes a
label.

**Check cheaply before the push, and gate once after it.** A ship gate run
before the push attests a head the PR doesn't have yet, so its status can never
count. The check before the push is there to catch a resolution that breaks the
code it touched.

---

## 1. Find a checkout of the PR's branch

```
gh pr view <n> --json state,isCrossRepository,headRefName,baseRefName
```

- **Not open** → say so and stop: a report to the person, nothing on the PR.
- **`isCrossRepository` true** → stop on the PR. The head lives in a fork, so
  fetching and pushing `headRefName` on `origin` would reach a different
  branch, or none. The fork's owner resolves it.

`<base>` is the PR's `baseRefName`: the PR names the branch it merges into.

`git fetch origin <headRefName> <base>` once, then find the worktree on
`headRefName` with `git worktree list --porcelain`. Where there is none, add
one on the PR's existing branch — never a new branch:

```
git worktree add <path> <headRefName>
```

with `<path>` wherever the project's instructions keep worktrees, else a
sibling directory of the main checkout named after the branch. A local branch
that does not exist yet is created by that command, tracking
`origin/<headRefName>`.

Hold the worktree's absolute path as `<worktree>`. Every read and edit from here
targets it, and every git command runs as `git -C <worktree> …`.

**A locked worktree stops here.** `git worktree list --porcelain` prints a
`locked` line under it when it is (git 2.36 and later; older git omits the
line, so there the check finds nothing), and that is a person saying they are
in there. Leave it alone and stop on the PR, saying the worktree is locked and
who holds it where the reason says.

**A worktree with uncommitted changes stops here.**
`git -C <worktree> status --porcelain` listing anything means someone's work in
progress. Stop on the PR, saying what is dirty: a merge started over it mixes
the two.

**Then make it current.** Compare the local branch with `origin/<headRefName>`
(`git -C <worktree> rev-list --left-right --count origin/<headRefName>...HEAD`):

- **Behind only** → `git -C <worktree> merge --ff-only origin/<headRefName>`.
- **Ahead** (only) → stop on the PR, naming the unpushed commits
  (`git -C <worktree> log --oneline origin/<headRefName>..HEAD`). They are
  someone's work the PR does not have, and the push would carry them out
  with the merge.
- **Diverged** (both behind and ahead) → stop on the PR. A resolution merged
  onto a stale local tip pushes as a rejected non-fast-forward, or worse, a
  forced one.

Every refusal above comes before any merge starts.

## 2. Bring the base in, and resolve

```
git -C <worktree> merge --no-commit --no-ff origin/<base>
```

A merge, never a rebase. A rebase rewrites the commits the PR's reviews were
made against and can only be pushed by force, which overwrites whatever a peer,
a bot or a review pass pushed meanwhile. A merge commit adds one commit on top,
and a squash merge folds it away. `--no-commit --no-ff` keeps a merge that
turns out clean from advancing the branch before this skill has decided
anything.

**A merge with no conflicts means there was nothing to resolve.** GitHub had
not recomputed, or someone resolved it already. If `MERGE_HEAD` exists, run
`git -C <worktree> merge --abort` first; an already-up-to-date result started
no merge. Say there was nothing to resolve, and stop: nothing on the PR. A PR
that is merely behind its base is GitHub's to update.

Record the conflicted paths before touching anything:
`git -C <worktree> diff --name-only --diff-filter=U`. Step 3 checks exactly
these.

Resolve each one. Where a resolution is mechanical — both sides adding
neighbouring lines, a rename on one side, an import list both extended —
resolve it and say how.

**Where the two sides disagree about behavior, abort and push nothing.**
Choosing between two intents is a person's decision. Run
`git -C <worktree> merge --abort`, then stop on the PR, naming the conflicted
paths and saying which of them the sides disagree on, and how. The mechanical
ones are not resolved for a person to inherit. The abort leaves the branch as
the PR has it.

## 3. Check what the conflict touched, before the push

The project's instructions say how its tests run — `CLAUDE.md`, `AGENTS.md`,
the README, or a contributing guide. Find the tests that cover **the conflicted
paths from step 2 only** — not the branch's whole diff against the base — and
run those: named test files only, never a directory or the whole suite. A path
that is itself a test runs as itself. The PR's CI runs everything once the
resolution is pushed.

**A failure is a broken resolution. Fix nothing: abort the merge on the first
failure** (`git -C <worktree> merge --abort`) **and stop on the PR**, with the
failing test and its output. A test that cannot run — a missing runtime, an
unknown command — has not passed, and stops the same way. A repair here would
be a behaviour change no review saw. A check that fails after the conflicts
were all resolved mechanically means the two changes break each other; say so
in the comment, since which one gives way is a person's call.

**No test covering the conflicted paths** is different: nothing failed. Go on,
and say in the merge commit and the report that nothing checked the resolution
before the push.

Then conclude the merge: `git -C <worktree> commit --no-edit`, adding that line
where nothing checked the resolution. One merge commit, never split.

## 4. Push the resolution

```
git -C <worktree> push origin HEAD:<headRefName>
```

Never `--force`, and never `--force-with-lease`. A rejection means the remote
moved since step 1. Drop the local merge commit first —
`git -C <worktree> reset --keep HEAD^1`, back to the pre-merge tip, which is
what the remote had in step 1 — or the branch reads as diverged from then on.
Then go back to step 1's *make it current* and start again from there, rather
than overriding the remote.

## 5. Run the ship gate once, on the pushed head

A project whose merge needs a locally posted status — a signoff its CI cannot
produce — names the command that posts it in its instructions (`CLAUDE.md`,
`AGENTS.md`, or a `CLAUDE.local.md` beside either):

```markdown
## Ship gate
- run: `bin/ci`
```

**No such section → skip this step.** CI is the gate.

**First confirm the head, read fresh.** `git -C <worktree> rev-parse HEAD` must
equal the branch's tip on the remote — the SHA in the first column of this,
read immediately before the gate:

```
git -C <worktree> ls-remote origin refs/heads/<headRefName>
```

Read the remote rather than `gh pr view --json headRefOid`, which can lag for a
moment after a push. If they differ, someone pushed since the resolution, and a
gate run now would attest the wrong commit: do not run it, and stop on the PR,
saying someone pushed since the resolution.

Where they match, run the command once, from `<worktree>`, with nothing
committed or pushed after it. It runs whole; the conflicted paths play no part.

- **Zero** → the status is posted.
- **Non-zero** → stop on the PR with the failing output, and repair nothing. A
  denied permission is a failure too: name the permission the session lacks.
  The resolution was pushed and stays, and the failing status keeps the PR
  from merging.

## 6. Report

Read the PR once — `gh pr view <n> --json state,headRefOid,statusCheckRollup` —
and report what you find, not what you did:

> "PR #<n>: resolved <k> conflicted files, all mechanical — <how, per file>;
> checked <the tests that ran | nothing covered them>, and pushed <short SHA>.
> <Ship gate passed | Ship gate failed — the output is above, and the PR stays
> unmerged | No ship gate, so CI decides>. <Any failing check the rollup
> names.>"

Where the skill stopped, report the stop's reason and the comment it posted
instead. Name the outcome as one of: pushed a resolution, nothing to resolve,
or stopped.

Leave the worktree in place.

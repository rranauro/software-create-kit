---
name: start-ticket
description: Take one GitHub issue, named by number, to an open pull request with nobody answering anything — a worktree Claude Code makes and wires, a plan from the designer where the issue has none, the implementer, a simplification pass and a shape review, the verifier, then the PR — recording every assumption on the issue. Use when someone asks to build, implement, start or work on a ticket or issue by its number ("let's build ticket 41"), unless the project's own instructions route ticket work elsewhere.
license: MIT — Copyright (c) 2026 Ron Ranauro, https://github.com/rranauro/software-create-kit
---

# Start Ticket

Lead one ticket from its issue to an open pull request. You read, launch the
kit's agents — and one built-in discovery pass — and accept their work; they design and build. Nobody is there to
answer: where a step needs a choice, take the one the issue and plan lean to,
append it to the issue's assumptions record — load, through the Skill tool,
the skill that stores and finds a ticket's artifacts — and go on. A person
present steers you in conversation. **The run ends once the PR is open** — no
waiting on review or merge.

**Arguments:** `$ARGUMENTS` — an issue number or URL; with none, ask. Where the
project's own instructions route ticket work elsewhere, those win: follow them,
and say so. Typed as `/build:start-ticket <n>`, this runs as written.

## 1 · Read the issue

`gh issue view <n> --json title,body,labels,comments`; find the project's base
branch as `<base>` — load, through the Skill tool, the skill that finds what a
project's rules say. The body must state testable acceptance criteria and what
is out of scope. Missing either: stop the ticket — load, through the Skill
tool, the skill that records a stopped ticket — naming which; a criterion you
wrote is one nobody agreed to. `kit-blocked` on it: stop the same way, quoting its reason; a person
present can tell you to go on.

## 2 · The worktree

A worktree on a `<n>-*` branch in `git worktree list --porcelain` is this
ticket's: resume it, never make a second. Otherwise load, through the Skill
tool, the skill that makes a worktree on a named branch with a given checkout:
a local `<n>-*` branch is `<branch>`, checked out with
`git checkout <branch>` — never reset, it may hold unpushed work; with none,
`<branch>` is `<n>-<slug>` (title, lowercase, hyphens, ≤ 50 chars), checked out
with `git checkout --no-track -B <branch> origin/<base>`.
Where the project declares `server`, drop an earlier run's server mark:
`${CLAUDE_PLUGIN_ROOT}/agent-scripts/worktree-server.sh forget --path <worktree>`.
It is one call. Every read, edit and agent from here works in `<worktree>`.

## 3 · The plan

A plan is the issue's stored plan, found through the artifacts skill, or a block
in the body naming the agreed approach and the alternatives it beat; a body
that only reads as settled is not one. With none, first map the code: launch
the built-in `Explore` with `model: haiku` — it is no kit agent and pins no
model — briefed with the issue's title and body and `<worktree>`, to list the
files, call sites and records or schemas the ticket touches, each as a path
with `file:line`, and to locate, not judge. Then launch
`designer` with the issue number, `<worktree>` and that result, labelled a map
to start reading from, not evidence. A pass that fails or returns nothing adds
no map: launch `designer` with the issue number and `<worktree>` alone. One
that stores no plan ends the run: stop the ticket the same way, with its
reason.

## 4 · Build and review

Launch `implementer` with the issue number, `<worktree>` and `origin/<base>` as
the base ref. An implementer that commits nothing ends the run: stop the
ticket the same way, with its reason.

Then clean the build up before anyone judges it. Take the built head's SHA —
`git -C <worktree> rev-parse HEAD` — and, in one message, relaunch
`implementer` with the same three for a simplification pass over the change,
and launch `shape-reviewer` with `origin/<base>` and that SHA. The pass commits
in the same worktree while the review reads, so the review gets a SHA, never
`HEAD`: it reads only committed refs. Wait for both to report before acting on
either: two implementers in one worktree gate and commit each other's files.

The review hands back shape alternatives, or none. Only one with an After can
be adopted: adopt or ignore each, as the plan and criteria lean, like any
choice here; for a contested one, adopting means picking one of its Afters. An
accreted interface item or a column question is never built: record it as
left for a person. Append one item per decision to the assumptions record, in
that record's item format, as `start-ticket`: the alternative, adopted, ignored
or left, and why. With none, nothing is recorded. Adopted ones go back to
`implementer`, with the same three and the SHA they were judged at.

Then launch `verifier` with the same three, on the final head. Blocker and
Should-fix findings go back to `implementer`, then to `verifier` — two rounds
at most. No shape alternative goes to the PR. The kit's agents pin their own
model: launch them with none.

## 5 · The PR

From `<worktree>`, load, through the Skill tool, the skill that pushes an
implemented branch and opens its pull request, its body wired to the issue;
that body links the issue's assumptions record. Where a verifier
finding is left, add a line naming it: `gh pr view <pr> --json body`, the body
plus that line to a file in the project's tmp directory — load, through the
Skill tool, the skill that resolves the kit's working files — then
`gh pr edit <pr> --body-file <file>`. Report the PR's URL, and stop. A server
boots only where a step needs one, such as the PR body's screenshot capture.

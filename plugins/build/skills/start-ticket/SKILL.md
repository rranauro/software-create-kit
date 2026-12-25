---
name: start-ticket
description: Take one GitHub issue, named by number, to an open pull request with nobody answering anything — a worktree Claude Code makes and wires, a plan from the designer where the issue has none, the implementer, a simplification pass and a shape review, the verifier, a checked fold of the acceptance tests into the suite, then the PR — recording every assumption on the issue. Use when someone asks to build, implement, start or work on a ticket or issue by its number ("let's build ticket 41"), unless the project's own instructions route ticket work elsewhere — not when they ask to talk a ticket over or question it before starting it.
license: MIT — Copyright (c) 2026 Ron Ranauro, https://github.com/rranauro/software-create-kit
---

# Start Ticket

Lead one ticket from its issue to an open pull request. You read, launch the
kit's agents and accept their work; they design and build. Nobody is there to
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

Two more stops a person present does not lift, since an agent cannot build
either ticket yet. Both `ready-for-human` and `user-experience` on it, in the
project's spelling: a walkthrough ticket, a person's to walk — stop the same
way, pointing them to `/build:walk-ticket <n>`. Then its native blockers:

```
${CLAUDE_PLUGIN_ROOT}/agent-scripts/ticket-blockers.sh <n>
```

Each line it prints is a blocker not closed as completed: stop the same way,
naming each; the blocker closing as completed, or its link removed, clears the
stop. Nothing printed is clear. A failed lookup stops the same way, saying so;
a re-run whose lookup succeeds clears it.

Once these checks pass, write the checkpoint, pending the worktree.

## The checkpoint

A run can end without deciding to: Claude Code can make it hand back mid-step,
such as while it waits on an agent. A run cut off runs nothing afterwards, so
its record is written before each step that can be cut off, never on the way
out. The checkpoint is one comment on the issue, opening with
`<!-- kit-run -->` on its own first line:

```
<!-- kit-run -->
This is a run's last checkpoint. With no run live, the run ended here before
finishing: not a stop, and a re-run of the ticket resumes the committed work.
A PR from the branch below created after this comment outranks it: that run
reached its PR (`gh pr list --head <branch> --state all --json createdAt`).

- Pending: <the step about to start>
- Head: <git -C <worktree> rev-parse HEAD, or none yet>
- Work: branch `<branch>`, worktree `<worktree>` (or none yet)
```

Write it once step 1's checks pass, then rewrite it in place before each step
that waits: the worktree, the designer where it runs, the implementer, the
simplification pass and shape review, the verifier each round, the fold, the
fold's check, undoing a fold, and the PR.
Find it by its marker in `gh issue view <n> --json comments`; its id is the
number after `#issuecomment-` in its `url`. The first write posts a fresh one,
then deletes any earlier run's `kit-run` comment — the new record before the
old one goes — so its `createdAt` marks this run's start; within the run,
rewrite only that one, in place. Where the old one was pending the fold, its
check or an undo, every `Pending` line this run writes adds "and undoing an
earlier run's fold" until step 4 has undone it: the old comment is gone by
then, and a run cut off before the undo must leave the next one that fact.

```
gh api --method PATCH repos/{owner}/{repo}/issues/comments/<id> -F body=@- <<'EOF'
<!-- kit-run -->
…
EOF
```

Post the first with `gh issue comment <n> --body-file -`. A checkpoint that
won't write is named in the run's final report, and the run goes on: a missing
checkpoint never stops a buildable ticket.

It goes once the run has its outcome. With the PR open, delete it
(`gh api --method DELETE repos/{owner}/{repo}/issues/comments/<id>`): the PR
is the record now. On a stop, whether yours or one an agent you launched
recorded, delete it only once a `<!-- kit-stop -->` comment written after it
is on the issue — the record, then removing its stand-in; an older one is an
earlier run's. A checkpoint that says a fold is to be undone stays through a
stop, so the next run still undoes and records it. A stop that went unrecorded leaves it
in place. A stop after the PR exists goes on the PR and changes nothing here.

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
that only reads as settled is not one. With none, rewrite the checkpoint, then
launch `designer` with the
issue number and `<worktree>`. One that stores no plan ends the run: stop the
ticket the same way, with its reason.

## 4 · Build and review

On a resumed branch, first undo what an earlier run left of a fold, as *Undoing
a fold* says, so the build runs against frozen tests again: where its step 2
finds a standing fold commit, or this run's checkpoint still says a fold is to
be undone, whatever the tree holds.

Rewrite the checkpoint before each launch in this step, naming what it waits
on. Launch `implementer` with the issue number, `<worktree>` and `origin/<base>` as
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
at most. No shape alternative goes to the PR. The agents pin their own model:
launch them with none.

After the last verifier round, whatever findings are left, fold the acceptance
tests, frozen until now, into the suite. Take the SHA before the fold —
`git -C <worktree> rev-parse HEAD` — and relaunch `implementer` with the same
three to fold them. Folded: relaunch `verifier` with the same three and that SHA
to check the fold. It holds: go on. Not folded, or the check fails: undo it as
below, with no second try, and go on. Nothing to fold, every criterion having
been dropped: go on, with nothing to undo or tell the PR.

### Undoing a fold

First rewrite the checkpoint, pending undoing a fold; it stands until step 3 is
done, so a run cut off part-way leaves the undo to the next. Then, from
`<worktree>`:

1. **Uncommitted paths the fold left.** `git reset -q`, since stash refuses a
   path whose deletion is staged. Then list them with
   `git status --porcelain --untracked-files=all`, leaving out the symlinks the
   worktree was wired with, and anything the implementer refused to fold over;
   with any left, `git stash push -u -m 'Undone test fold for #<n>' -- <paths>`.
   Always name the paths, or the stash takes the symlinks too. Stashed, not
   discarded: on a resumed branch they may be someone's.
2. **What the fold committed.**
   - **This run's fold:** where HEAD is no longer the SHA before the fold,
     `git revert --no-edit <pre-fold sha>..HEAD`, however many commits that is.
     Then `git diff <pre-fold sha> HEAD` must be empty.
   - **An earlier run's**, whose SHA is lost: the frozen files are those of the
     `Acceptance tests for #<n>` commit. With no such commit, or with
     `git diff <tests-sha> HEAD -- <frozen files>` empty, no fold is standing:
     revert nothing. Otherwise find it:
     `git log -1 --format='%H %s' --grep='Fold acceptance tests for #<n>' origin/<base>..HEAD`.
     A subject that is exactly the fold's is a standing fold:
     `git revert --no-edit <sha>`, and that diff must then be empty. Any other
     subject, or nothing, is no standing fold: revert nothing and go on, since a
     changed frozen file is the verifier's to report.

   A revert that does not finish, or a check that fails: `git revert --abort`
   where one is in progress, and stop the ticket the same way. What clears an
   earlier run's is the frozen files back on the branch as the tests commit has
   them, and the folded copies gone; the stop says so.
3. **The record.** Always append one item to the assumptions record, as
   `start-ticket`: the fold was undone and why, with the stash if there is one,
   and the fold's own items above no longer hold.

## 5 · The PR

Rewrite the checkpoint, then, from `<worktree>`, load, through the Skill tool, the skill that pushes an
implemented branch and opens its pull request, its body wired to the issue;
that body links the issue's assumptions record. Where this run's fold was
undone or not made, the body it opens with also says that the acceptance tests
are still one file per criterion, and why. That skill keeps working after
the PR exists, so delete the checkpoint the moment the PR is open, before
anything after it. Two things change the body of a PR that is already open: a
verifier finding that is left adds a line naming it, and on a branch whose PR
was open before this run, the one-file-per-criterion line is added where this
run's fold was undone or not made, and removed where it held. Either way:
`gh pr view <pr> --json body`, the changed body to a file in the project's tmp
directory — load, through the Skill tool, the skill that resolves the kit's
working files — then
`gh pr edit <pr> --body-file <file>`. Report the PR's URL, and stop. A server
boots only where a step needs one, such as the PR body's screenshot capture.

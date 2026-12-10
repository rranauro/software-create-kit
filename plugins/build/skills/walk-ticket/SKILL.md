---
name: walk-ticket
description: Walk a branch in the running app with the person looking at it — one step at a time against a checklist derived from the issue's acceptance criteria and kept on the issue, or, on a catch-all polish ticket, one reported problem at a time — and fix each problem inline after they approve it, or file it as its own ticket. Run by a person as `/build:walk-ticket <issue>`; a new session resumes from the issue.
disable-model-invocation: true
license: MIT — Copyright (c) 2026 Ron Ranauro, https://github.com/rranauro/software-create-kit
---

# Walk Ticket

Sit with a person in the running app and deal with what they find. Each problem
they report is fixed on the branch, after they approve that fix, or filed as its
own ticket. Only their report moves anything forward: you present, they look.

**Arguments:** `$ARGUMENTS` — an issue number or URL, optionally followed by
free-text notes ("skip the admin screens", the worktree path to resume, the
standing arrangement). With no issue, ask. Treat the notes as scope input.

The session has two entries and one loop:

- **The walk** — the issue has acceptance criteria the branch's diff gives
  observable steps for. Derive a finite list, persist it on the issue, present
  one step at a time. What fails without it is *coming back*: when a step
  surfaces a bug and the session turns to fixing it, a position held only in
  the transcript is buried by the detour or erased by a compaction. On the
  issue, resuming is a read instead of a scroll-back.
- **The polish loop** — the issue is a catch-all: "smooth the rough edges before
  launch", "fix whatever the walk turned up". The person reports problems for as
  long as they have them, often across many sessions. Signals: the body has no
  single deliverable, the acceptance criteria are a checklist of unrelated
  outcomes, the labels lean `epic` / `Technical Debt`.

Both feed **fix-or-file**. A scoped issue with one agreed change that is not
built yet is a ticket to build by its number, not this.

What it leans on, each a skill loaded through the Skill tool by what it does:
the skill that stores and finds a ticket's artifacts for the walkthrough, the
one that resolves and runs the project's gates before each fix's commit, the
one that resolves the design skills a project configures for placement, the one
that drafts a lean ticket and the one that adds the kit's fields to a filed
ticket, the one that pushes an implemented branch and opens its pull request,
after `/simplify` where the session has it, to land, and the one that reclaims a worktree after the
merge.

## Rules

- **One at a time, then stop.** One step, or one problem, per turn. Never render
  two steps in a turn, and never the list mid-walk — it is shown once, at
  `confirm-list`.
- **Never mark a step from your own expectation.** Only the person's report
  advances the walk. Presenting a step and marking it in the same turn records
  what you predicted rather than what they saw — the one failure that makes the
  walk worthless.
- **Ask before editing, every time.** Approval for one fix is not approval for
  the next; a plan-level "proceed" and `acceptEdits` mode carry neither. The
  person decides what gets touched.
- **All work happens in the worktree.** Every Read, Edit and Write targets its
  path, resolved from `git worktree list --porcelain` rather than assumed — the
  layout may be the project's. The tool cwd stays at the main checkout.
- **One branch, many small commits.** Every fix lands on the issue's branch,
  one commit per fix. Never commit to the base branch.
- **State lives on the issue and in git, not in context.** The walk's position
  is the walkthrough comment; a fix is a commit; a deferral is a filed ticket.
  A decision in none of them is lost when the session ends.
- **A ticket is for an unknown fix shape, not for deferring known work.** A
  change you can name in one sentence that meets the inline bar is done now.
  Filing to avoid a small fix is the failure this loop falls into most easily.
- **Don't boot the app on your own terms.** A declared server answers only as
  *The app's server* below says.

## 1 · Find the work

Find the project's base branch as `<base>` — load, through the Skill tool, the
skill that finds what a project's rules say — and read the issue: `gh issue view <n> --json title,body,labels,comments`.

**The worktree.** A worktree on an `<n>-*` branch in `git worktree list
--porcelain` is this issue's: take it. A `locked` line under it is a person
saying they are in there — say so, and touch nothing until they unlock it (git
before 2.36 omits the line, and the session goes on). With none, a catch-all
issue, or one with a `walkthrough` artifact (a walk whose checkout was
reclaimed), gets one; any other has nothing to walk. Load, through the Skill
tool, the skill that makes a worktree on a named branch with a given checkout:
a local `<n>-*` branch is `<branch>`, checked out
with `git checkout <branch>` — never reset, it may hold unpushed work; with no
local branch but an `origin/<n>-*` one, `<branch>` is that, checked out with
`git checkout --no-track -B <branch> origin/<branch>`, so the fixes already
pushed come back; with neither, `<branch>` is `<n>-<slug>` (title, lowercase,
hyphens, ≤ 50 chars), checked out with
`git checkout --no-track -B <branch> origin/<base>`. Whether taken or made,
where the project declares `server`, drop an earlier session's server mark:
`${CLAUDE_PLUGIN_ROOT}/agent-scripts/worktree-server.sh forget --path <worktree>`.
Take nothing else from how a ticket is built: no plan check, no agents, and no
`/plan:architect` for the issue itself. A plan stored on the issue, if one
exists, is context.

Nothing reclaims a worktree unless a person asks, so the session needs no fence
of its own; a reclaim between sessions loses only the checkout, which this step
rebuilds. The issue keeps the record.

**Confirm the work is all in one place.** Resuming is where work leaks:

1. `git -C <worktree> status` — uncommitted changes are work in progress the
   person forgot or a fix never committed. Show them and ask which.
2. `git -C <worktree> log --oneline origin/<base>..HEAD` — the fixes so far.
   This list *is* your memory of the ticket; read it before asking what's done.
3. `git log --oneline origin/<base>..HEAD` **in the main checkout** — must be
   empty. Anything here landed on the wrong branch.
4. Exactly one worktree for this issue number. A second is the trap of one
   ticket in two checkouts: the server boots in the stale one and fixes read
   as "not working".

Report the commit list back as the resume summary.

## 2 · Choose the entry

- **A walkthrough is stored on the issue** →
  `resume`. Check it before anything else: a walk started in a removed worktree
  or on another machine still has its comment, and starting over from `w1`
  would discard what was already verified.
- **A catch-all issue** → the polish loop, at `confirm-scope`.
- **Acceptance criteria the diff gives observable steps for** → the walk, at
  `derive-steps`. No worktree, or an empty `origin/<base>..HEAD`, is nothing to
  walk: say so and stop.

State the choice and its reason in one line. The person can redirect it.

## 3 · The app's server

The project's `## Worktrees` decides how the person reaches the app. Before the
first step that needs it — the walk's first `present-step`, or `confirm-scope`
— and on every resume:

- **A declared worktree server** → load, through the Skill tool, the skill that
  boots a worktree's server, and make it answer against the worktree, passing the `stop`
  line, and give the URL its record names in place of a run command. It lives
  as long as the session does: landing, a `stop`, or the end of the session
  ends it with that rule's `stop` call.
- **It does not come up** → relay the record as that rule says, then give
  the no-server line, so the person runs it by hand and the session goes on.
- **No server declared** → the run command for the worktree and the URL.

Say how to reach the app once per session. After that, they are there.

## The walk

### The artifact

The `walkthrough` artifact, stored where the kit stores one — a marked comment
on the issue, the only copy. It is both the live position and the record: it is
what outlives the worktree, and what whoever decides whether to ship reads.

PATCH it on every `record-result`, before anything else — a position not in the
comment does not exist. A network call between each answer and the next
question is the price of one copy. A failed PATCH is retried once; failing
again, tell the person their position was not saved before asking anything else.

```markdown
# Walkthrough — #1161 Field values render as plain text
Branch: 1161-plain-text-fields · Derived from AC + diff

- [x] w1 · Open a page with a text field, click into it — editor opens inline
- [ ] w2 · Type `<b>bold</b>`, blur — renders as literal text, not markup  ← CURRENT
- [~] w3 · Skipped — no nested field on this theme
- [!] w4 · Reorder two rows — order persists after reload → #1187
```

| Marker | Meaning |
|---|---|
| `[ ]` | Pending — not yet walked, or failed, fixed, and awaiting re-verification |
| `[x]` | Passed — the person reported the expected observation |
| `[~]` | Skipped — the person declined it; append their reason, if any |
| `[!]` | Failed — append the filed issue number, or the commit if fixed inline |

Exactly one step carries `← CURRENT`: the first `[ ]` in list order.

### `derive-steps` — turn the ticket into observable steps

Read the acceptance criteria — *outcomes* ("field values render as plain
text"), which say what must be true, not how to see it. Then `git -C <worktree>
diff origin/<base>...HEAD`: the templates, controllers and views it touches are
the screens the person has to reach, which turns an outcome into a path. A
criterion with no reachable surface in the diff is a step you cannot derive —
say so rather than inventing a plausible click path.

**One step = one thing the person observes**, with the navigation to reach it
folded in: not one per click, not one per criterion. A criterion that is several
observations across two screens is several steps; three clicks with one visible
result are one. Write each as what to do → what should happen, concrete enough
that nobody guesses which button, short enough to read in one breath.

### `confirm-list` — show the whole list, once

The only turn that renders more than one step. Present the list, numbered, and
ask the person to merge, split, reorder or drop anything — granularity is their
call, and a list they shaped is one they follow. State what you could **not**
derive: criteria with no surface in the diff, behaviour that needs data they may
not have. A silent omission reads as coverage.

**Do not write the artifact or present a step until they approve the list.**

### `write-artifact` — persist it

Store it as the issue's walkthrough, in the format above. Give every step a
stable `w<n>` id at creation and never renumber: commits, filed tickets and
notes name these ids, and renumbering breaks every reference at once. Mark `w1`
`← CURRENT`, then `present-step`.

### `present-step` — one step

Render the current step alone: its id, what to do, what should happen. No recap
of earlier steps, no preview of the next. Say what the person can report: what
they saw, `skip`, or `stop`. Then **end the turn** — no narration, no guess at
whether it will pass.

### `record-result` — advance on the person's report

Update the comment first, then respond:

- **It matches** → `[x]`, move `← CURRENT` to the next `[ ]`, `present-step`.
- **They skip it** → `[~]` with their reason, move `← CURRENT`, `present-step`.
  Never argue for the step; a skip is a first-class outcome, recorded as
  unverified. A step that can't be performed — missing data, a flag, a theme
  without the surface — is a skip with a reason, not a failure.
- **Something is wrong** → `[!]`, and into the loop at `intake`, carrying the
  step id. *Returning* says how it comes back.
- **`stop`** → leave the marker, stop the server, end. `resume` picks it up.

A report that doesn't map onto the current step is not its result: leave the
marker alone. A problem seen off the step — another screen, something else
broken — goes into the loop at `intake` with no step id. A person who takes the
session somewhere else entirely — a new idea, a question about the architecture
— you follow; the position is on the issue, and `resume` finds it when they
come back.

When no `[ ]` remains, `finish`.

### `resume` — pick up where the comment says

On a new session, on the person asking where you were, or after a long detour.
Read the walkthrough stored on the issue; report in two lines how many
passed, skipped and failed, and what is still open; then `present-step` for
`← CURRENT`. Do not re-derive the list or re-run `confirm-list` — the comment is
authoritative, over your memory of the session too.

If the branch has gained commits since the walk began, name them: a fix may have
invalidated a step marked `[x]`. Ask whether to re-arm it; don't on your own
judgment.

A list that turns out wrong mid-walk — an impossible order, a screen that
doesn't exist — is fixed in the comment with the person, keeping the ids of the
steps that survive. Don't push through a list you both know is wrong.

### `finish` — close the walk

Summarize the comment: passed, skipped with reasons,
failed with issue numbers or commits. The skipped and failed steps are the
point — they are what the branch has *not* been verified against, and the person
is about to weigh them against shipping. Leave the comment in place: it is the
record a PR reviewer reads in place of a claim that a walk happened.

Then ask: land (*Landing*), keep fixing, or stop. Land or stop stops the
server first. Keep fixing leaves it up and continues this session in the polish
loop's `intake`, on the same issue.

## The polish loop

### `confirm-scope` — state the arrangement

Summarize the acceptance criteria, noting which the commits from step 1 already
satisfy. Then state the working agreement in a line or two:

> "Standing arrangement: you report, I triage. Small fixes land inline on this
> branch after you approve each one; anything needing a design decision gets
> filed as its own ticket. Send the first one."

Then **stop and wait**. Do not go hunting for problems: unprompted sweeps make
churn nobody asked for and widen the branch's blast radius.

## Fix or file

### `intake` — one reported problem

The person reports a symptom: what they did, what they saw, what they expected,
often with a screenshot. From a walk step, its `[!]` is already in the comment —
have the comment current before you start, because a detour is where a walk most
often ends for good.

Before triaging, get to a **located cause**, not a guess. Reproduce it or find
the responsible code, following the project's own debugging protocol if
`CLAUDE.md` names one. Converge fast: if two or three focused checks haven't
found it, stop and say so — an unlocated cause is itself a triage signal. Edit
nothing yet.

Several reported at once: list them back, triage each, work them in the order
the person picks. One reporting something already fixed on the branch is likely
a stale server or the second-worktree trap — check which worktree the app runs
from before re-investigating.

### `triage` — inline, or its own ticket

Decide from the located cause, not from how the symptom looked.

**Fix inline when all of these hold:**
- You can state the change in one sentence.
- It's confined to code you've now read — roughly one file, template or method.
- No new or moved class, no migration, no change to a shared contract (API
  shape, generator output, component schema, public interface).
- Existing tests cover the surface, or one new example does.
- Reverting it is one `git revert`.

**File a ticket when any of these hold:**
- Two plausible fixes exist and choosing is a design decision.
- The cause is still unlocated after focused investigation.
- It adds or moves a class, changes a schema, or touches a generator, contract
  or subsystem you haven't read.
- The blast radius reaches files the person hasn't asked you to touch.
- The person says some version of "we should think about that".

**Ambiguous?** Show the one-sentence change and the files it touches, and let
the person call it. Say which way you're going and why, in one line, before
acting.

### `fix-inline` — the small fix

1. **Get approval for this fix**: what you'll change, and where.
2. Write the failing test first where the project's rules call for it — it
   proves the symptom was real once the session's memory is gone.
3. Make the change. Run the targeted test, then the file it lives in. Targeted
   runs need no permission; a directory or the full suite does.
4. A change that adds or moves a class runs the project's placement skill
   first — load, through the Skill tool, the skill that resolves the design
   skills a project configures — or, with none configured, your own placement judgment,
   said so. Polish branches accrete misplaced helpers
   because each looked too small to think about.
5. Load, through the Skill tool, the skill that resolves and runs the
   project's gates, and run them on this fix's uncommitted files, as a caller
   that commits does, then commit those files by name:
   **one commit per fix**, its subject naming the user-visible symptom — and,
   from a walk, the step id (`w4: row order lost after reload`). At landing these
   commits become the PR body.
6. From a walk, push it: `git -C <worktree> push origin <branch>`, never with
   force — a pushed fix survives a reclaim a person makes by hand. A rejected
   push stops the detour: say so, and leave the commits local.

A fix that turns out bigger than triaged: stop, revert it, and re-triage as
`file-ticket`. A growing change is how a polish PR becomes unreviewable.

### `file-ticket` — split it out

Load, through the Skill tool, the skill that drafts a lean ticket and the skill
that adds the kit's fields to a filed ticket, and file it with them.
State the problem and the desired outcome; freeze no implementation — the
implementer re-explores the code, and frozen detail rots. Carry across what only
this session knows: the reproduction, the located cause if found, the
alternatives considered — that is why it is worth filing rather than
remembering. Give it a kind as the project spells them (a spin-off is nearly
always `bug` or `enhancement`), reference this issue, and name the walk step if
it came from one. Tell the person the new number.

If its *how* needs settling first, offer to launch the `designer` agent
(`build:designer`) with the new issue's number and the current checkout, for that
item alone; if the *problem* itself is open, `/plan:architect`,
likewise. Do not start implementing what you just filed.

### Returning

- **From a walk, fixed inline** → flip `[!]` back to `[ ]` with the commit,
  restore `← CURRENT` to it, and `present-step`: the person re-walks the step to
  verify the fix. Never advance past it.
- **From a walk, filed** → leave `[!] → #<n>`, move `← CURRENT` to the next `[ ]`,
  `present-step`.
- **From a walk, a problem off the step** → the marker stays as it was; back to
  `present-step` for `← CURRENT`.
- **From the polish loop** → hand back for the person to verify in-app, then
  `intake`.

Fixes piling up past a handful mid-walk is a branch bigger than its walk — say
so; the person may finish the walk and keep fixing in the polish loop.

## Keep the issue honest

Cheap, and what makes resuming work. When something meaningful closes, not
after every commit: tick acceptance-criteria boxes as commits satisfy them
(`gh issue edit`), and keep the split-out ticket numbers visible on the issue — a
comment, or a list appended to the body.

## Landing

The person calls it; a catch-all has no natural end, so ask at a pause ("that's
the last one I've got for now") or at `finish`. Landing does **not** need the
issue finished: a polish branch ships better in batches than held open for
weeks, drifting from its base until its review is unreviewable. A branch far
behind its base is rebased or shipped, not left.

Run `/simplify` over the accumulated diff, in the worktree. No `/simplify` in
the session: skip the step, change nothing, and tell the person it was skipped —
never improvise a pass or hand them the command. Then, from the worktree, load,
through the Skill tool, the skill that pushes an implemented branch and opens
its pull request. From
there it is reviewed and merged like any other. For a branch of several fixes:

- **The PR body is the fix list** — one line per commit, in the person's terms,
  so reviewers see many-small, not one-large.
- **Ask whether the issue is done first.** A mid-stream batch must not close it,
  and the diff cannot tell a last batch from one more. When it lives on, open
  the PR as `part-of` the issue, with the body's other asks, so its body
  references the issue without closing it.

If the issue continues after the merge, ask: "Remove worktree `<path>`, or keep
it?" Only on yes, load, through the Skill tool, the skill that reclaims a
worktree, handing on their yes; on no, leave it. The next batch starts over at step 1, which makes a fresh worktree off
the updated `origin/<base>`.

## A session that ends

By design, at any point. Everything accepted is committed, everything deferred
is filed, and the walk's position is on the issue. Re-invoke
`/build:walk-ticket <issue>`: step 1 rebuilds the state from `git log`, and step 2
resumes the walk from its comment. A step the person reports passing that you
expected to fail is `[x]` — their observation is the evidence; yours was a
prediction.

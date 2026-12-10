---
name: new-pull-request
description: Push the current branch and open its pull request, its body filled from the project's pull request template and wired to the issue. Use when an implemented branch is handed off to push it and open its pull request, its body wired to the issue — as a ticket's build or a walk's landing does.
license: MIT — Copyright (c) 2026 Ron Ranauro, https://github.com/rranauro/software-create-kit
---

Create a GitHub pull request for the current branch.

First commit any uncommitted work, and confirm the branch is ready for a pull
request.

**Step 0 — Commit leftover work:**

A clean tree commits nothing; skip to Step 1. Otherwise find the project's base
branch as `<base>` — load, through the Skill tool, the skill that finds what a
project's rules say. If the current branch is `<base>`, `main` or `master`,
nothing commits directly to it: stop, naming the branch — load, through the
Skill tool, the skill that records a stopped ticket.

Load, through the Skill tool, the skill that resolves and runs the project's
gates, and run them on the uncommitted change, tracked and untracked, as a
caller that commits does. Fix what it
reports; what stays unresolved goes in the report, naming the gate. Files its
autofix rewrote belong to the commits below.

Then split the work by concern, defaulting to more than one commit. A commit is
one reviewable unit: a reviewer should read it, understand the single concern it
settles, and move on. Group so that:

- Code and its tests land **together**, never split across commits.
- A schema migration is always its own commit.
- A refactor is separate from new behaviour, even in the same file.
- Unrelated config or tooling changes stand alone.

Order by dependency — whatever a later commit reads must already exist by then.
In a Rails project that runs migration → model → service → controller → view. The
principle is the same anywhere: schema before the code reading it, the data layer
before its callers, callers before presentation.

Decide the split rather than confirm it. If the change genuinely is one
concern, say so and commit once: splitting is the default, not a rule every
change must meet. Stage each group's files by name, never `git add -A` or
`git add .`, and commit the groups in dependency order, so the tree builds at
every step. Where the branch has an issue, record the split as an assumption on
its assumptions record — load, through the Skill tool, the skill that stores
and finds a ticket's artifacts — as `new-pull-request` — a split is a grouping a person did not choose.

After committing, `git status` should show the tree clean; if a file was left
out of the split, say so. Report the commits as a set with
`git log --oneline origin/<base>..HEAD`.

**Step 1 — Push the branch:**
- If the branch has not been pushed or is behind, push it with `git push -u origin <branch>`.

**Step 2 — Analyze all changes:**
- Find the project's base branch from its rules, as `<base>`. `gh pr create`
  below takes `--base <base>`, since the PR's default target is the repository's
  default branch and a stated base may differ from it.
- Read the full diff with `git diff origin/<base>...HEAD` to understand every change.
- Review ALL commits (not just the latest) to build a complete picture.
- If the branch name starts with a number (e.g., `218-...`), that's the issue number.
- **Ask once whether the issue's set has a walkthrough ticket**, both labels in
  the project's spelling, as its rules translate a kit label, empty for one the
  project has none of — skip it, as *none*, where there is no issue:

  ```
  ${CLAUDE_PLUGIN_ROOT}/agent-scripts/walkthrough-ticket.sh <issue-number> --kind <user-experience> --human <ready-for-human>
  ```

  A number is the walkthrough ticket; nothing is *none*; a failure is *none*,
  and the confirmation says the lookup failed. Steps 3 and 3b both read this
  one answer.

**Step 3 — Write the body, then create the PR:**

Nothing here asks a person: each choice below says what settles it. Read the
issue's body and comments, not just its number — they carry its acceptance
criteria and its plan. In a repo other than the session's, load, through the
Skill tool, the skill that governs writing text into another repo, for the body.

**The template.** `gh pr create --body-file` does not apply the project's pull
request template, so the body fills it here. Read it from the base the PR
targets, never the branch being shipped: a template this branch adds or edits is
not the project's yet. List the three places GitHub looks, from the worktree's
root,

```
git ls-tree --name-only origin/<base> -- .github/ ./ docs/
```

and take the first `pull_request_template.md`, matched in any case, in
`.github/`, then the root, then `docs/`. Read it with
`${CLAUDE_PLUGIN_ROOT}/agent-scripts/base-show.sh origin/<base> <path>`. Fill it:
keep its headings and their order, replace its placeholder prose and HTML
comments with content, and tick each checklist item that holds.

**With none, the kit default** — these sections, in this order:

- **Description** — what the change is and why, in a few sentences.
- **User Impact** — what a user of the project sees or gets differently, or
  that nothing changes for them.
- **Instructions** — numbered steps a reviewer follows to validate it
  themselves, and what they see when it works.
- **Screenshots** — as *Screenshots* below says.

The kit never writes a template into the project. A rule the project's own rules
state about PR bodies governs this body over the defaults here.

**Always in the body**, at the top above the template's sections — or in the
template's own slot for the issue reference where it has one, never twice:

- **`Closes #N`** when the diff meets the issue's acceptance criteria; otherwise
  **`Part of #N`**, saying what is left, so the issue stays open for the rest. A
  bare `part-of` argument always gets `Part of #N`: the caller knows what the diff
  cannot show, and a `Closes` over it closes an unfinished issue. Never a bare
  `#N`, which links the issue but says nothing about whether it is done. The
  keyword goes in the body, since that is what closes the issue on merge; a
  title prefix does not.
- **One line linking the issue's assumptions record**, its marked comment's URL,
  where the issue has one — load, through the Skill tool, the skill that stores
  and finds a ticket's artifacts. A reviewer has to know which choices were made
  without a person.
- **One line naming the walkthrough ticket** where step 2 found one: this slice
  is not held for a look, because walkthrough ticket #<w> looks at the composed
  feature once every slice merges. No line where it found none.

**Screenshots.** Where the diff has a visible effect, ask for screenshots of it:
load, through the Skill tool, the skill that captures screenshots of a change's
visible effect. The project's own capture skill answers by its description,
since every project boots, signs in and seeds differently. Only a capture skill
the project itself ships answers: a general browser- or app-driving skill the
session happens to have is not one, and no capture uses the person's own
signed-in browser session unless the project's skill says it may. Hand it the worktree
path, the acceptance criteria and what each should show, and ask for one entry
per criterion it has something to show for, in one of three forms:

```
<caption naming the criterion>: <local image path>
<caption naming the criterion>: <uploaded URL>
Not captured — <why>. Would have shown: <what>
```

An entry in none of these forms is "Not captured", with what it would have shown.

- **A declared worktree server is the kit's to boot.** Where the project's
  `## Worktrees` declares one, load, through the Skill tool, the skill that boots
  a worktree's server, make it answer against the worktree first, and pass its
  URL, telling the capture skill to boot none of its own. A record other than
  `answering` or `booted` makes every screenshot that needed it "Not captured —
  <the record's reason>". Stop it with that skill's `stop` call right after
  capture, however capture went; a `still-answering` or `stop-failed` record is
  one line under the screenshots.
- **With no such skill in the session**, or only a general one, the section says
  "Not captured — no capture skill in this project".
- **A change with no visible effect** says "None — no visual change".

Read each image before using it: an error page or a sign-in form proves nothing,
and is "Not captured". Captured images go in the template's screenshots section,
or a `Screenshots` section added at its end where it has none, each on a line of
its own as `![<criterion> — <caption>](<local path or uploaded URL>)`. Step 3a
uploads each local path once the PR exists, so keep those images on disk until
then. **A capture that fails
never stops the pass**: write "Not captured — <why>" and carry on.

Write the body to a file in a fresh temporary directory outside the worktree;
the PR is the copy anyone reads.

- Title: short, imperative, under 72 characters. Captures the primary change.

```
gh pr create --base <base> --title "the pr title" --body-file <the body file, plus the footer>
```

**The footer is the one the host's attribution instruction prescribes for PR
descriptions**, or none if it prescribes none. Never a `Co-Authored-By` line:
that is a commit trailer, inert in a PR body and at odds
with the host's footer.

**Step 3a — Attach the screenshots:**

Right after the PR exists, run from the worktree:

```
${CLAUDE_PLUGIN_ROOT}/agent-scripts/pr-body-attach.sh <pr-number>
```

A non-zero exit means the body could not be read or written: report it and
carry on, since the PR stands.

**Step 3b — Carry a hold forward, if the issue asked for one:**

A `kit-hold` set while a person settled the ticket must reach the PR before the CI
gate does. If this PR names an issue — `Closes` or `Part of` — check whether that
issue carries `kit-hold`, in the project's spelling as its rules translate it.
A project with no hold label has no hold to carry; skip this step.

```
gh issue view <issue-number> --json labels -q '.labels[].name'
```

If it does not, there is no hold to carry; skip the rest of this step.

**Where it does and step 2 found a walkthrough ticket, do not carry it**, and say in
the confirmation that the issue's `kit-hold` was not carried onto the PR because
walkthrough ticket #<w> takes this slice's look, after every slice merges. Leave the
label on the issue. A walkthrough ticket stands in only for a look; a person who
still wants this PR held adds the label to it.

Where it does and step 2 found none, apply the same label to the new PR before
printing the URL:

```
gh pr edit <pr-number> --add-label kit-hold
```

A refused write is reported, never skipped or worked around, as `docs/labels.md`
*A mark that will not apply is reported, never skipped* says, which also carries the
fix.

The confirmation says plainly which it is, since a held PR looks identical to an
ignored one: the PR is open and **held** (`kit-hold`), so the CI gate skips it,
and removing the label releases it; or the label was refused, naming it, and the
PR is open and **not** held.

**Step 3c — Post the Claude review:**

Load, through the Skill tool, the skill that reviews a pull request, and ask it
for the review of the PR you just opened, posted as its comment, from this
session. Wait for it to finish before going on. It comes after the hold
because the review's votes take minutes, and a hold must not wait on them.

Every PR this skill opens gets it, in any project; nothing the project
declares turns it on or off. The one exception is a person who told you they
want no review of this PR: then ask for none, and nothing stamps the PR. The
review stamps the PR before it starts and replaces the stamp when it lands — the
stamp is what lets a later review tell one that never landed from one never run.
A review that fails leaves the stamp, which reads as a missing review: report
the failure and carry on, since the PR stands. Ask for it once; a re-run posts a
second review.

**Step 4 — Confirm:**
Print the PR URL so the user can review it.

**Arguments:** $ARGUMENTS
A bare `part-of` token is read by Step 3 and is not
guidance. `part-of` is passed by a caller that knows this PR does not finish its
issue.
Anything else is
guidance for the PR title, scope, or target branch (e.g.,
`/build:new-pull-request ready for review` → mention readiness in the description).

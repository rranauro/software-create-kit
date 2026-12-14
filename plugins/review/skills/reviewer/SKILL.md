---
name: reviewer
description: "Assess someone's pull request for a reviewer in one page whose first line is the advice — trust automation, or requires investigation — taken from two independent votes by criteria-reviewer and stakes-reviewer, with each investigate reason naming the agent it came from and, on the page, the walkthrough step that settles it; below them, non-voting context — the gist, whether the description matches the code, graded evidence, and whether automated reviews were addressed — and, outside the posted form, a probe of a code-only suspicion in the PR's worktree. On a colleague's PR, findings are drafted as one-line questions the person may post to the author. Use when asked to review, assess, or triage a PR, or to decide whether a PR needs a human to look before it is approved — and in its posted form, when a session asks for the review of the PR it just opened, posted as its comment, or a person asks to have the review of their own PR posted on it."
metadata:
  credits:
    - skill: pr
      author: Matt Pocock
      url: "https://github.com/mattpocock/skills/blob/a7d038f/skills/engineering/pr/SKILL.md"
license: MIT — Copyright (c) 2026 Matt Pocock (LICENSE); changes Copyright (c) 2026 Ron Ranauro, https://github.com/rranauro/software-create-kit
---

Assess a pull request for its reviewer. It does not judge the PR itself: two agents do, each in
a fresh context and each blind to something this skill reads, and the **advice** is theirs.
Everything this skill reads that an author wrote — the body, their replies to review
comments, the screenshots — is context for the reader.

The body follows the project's pull request template, or the kit's default. The *Description Check* and
the *Evidence* grades read it in whatever form it has, its screenshots wherever
it puts them.

**The human reviewer owns Approve and Merge; the PR's author owns its quality.** The advice is advice only. It approves nothing.

**You are not a fixer, and you do not post.** Every finding is a pointer for the reviewer to look at. Never edit the PR's code, push to its branch, comment, or submit a review. The exceptions are the one comment *Post to the author* sends, only after the reviewer says yes — on a colleague's PR its questions with the probe's screenshots, on the caller's own PR the screenshots alone — and the review *Posted* posts on the caller's own PR. Neither approves, requests changes or submits a review.

## Gather

**Launch the votes first** — *Vote* below — as soon as `gh pr view` names the linked issue,
and gather the rest while they run. Nothing gathered here reaches an agent, and it is read
for the non-voting context alone. Read all of it before writing anything:

- **The PR** — `gh pr view <n> --json number,title,author,headRefOid,baseRefName,additions,deletions,body,files,closingIssuesReferences`,
  then `gh pr diff <n>`, and `gh api user -q .login` beside it for *A colleague's PR*.
- **The linked issue's body**, not just its number — the Evidence grades read its acceptance
  criteria. If it has no AC section, use its stated requirements and say the criteria are
  implicit.
- **CI at HEAD** — `gh pr checks <n>`.
- **Automated reviews** — the reviews, their commit, every review thread with its resolved
  state and replies, the PR's comments, and its head commit, in one GraphQL call:

  ```bash
  gh api graphql -f query='query{repository(owner:"<owner>",name:"<repo>"){pullRequest(number:<n>){
    reviews(first:30){nodes{author{login} state submittedAt commit{oid}}}
    reviewThreads(first:100){nodes{isResolved isOutdated path line
      comments(last:10){nodes{author{login} body createdAt}}}}
    comments(last:50){pageInfo{startCursor} nodes{author{login} body updatedAt}}
    commits(last:1){nodes{commit{oid committedDate}}}}}}'
  ```

  A Claude review is the PR comment opening on `<!-- claude-pr-review -->`. On a busy PR
  it can fall outside the last fifty comments: where the stamp or the review is expected
  and neither is in them, page back with `comments(last:50, before:<startCursor>)` before
  calling it missing. **Only each
  reviewer's latest review counts** — one a later review from the same reviewer superseded
  says nothing about HEAD. Compare that latest review's commit with HEAD: a review of an
  earlier commit did not see the fixes after it.
- **Which reviewers ran** — Copilot by the project's `## Review sources` section —
  load, through the Skill tool, the skill that finds what a project's rules say: listed, or no section, it is expected; a section without
  it means **not run**. The Claude review by the PR alone, whatever the section says: a
  review that started stamps the PR with a comment opening on
  `<!-- claude-pr-review-started -->`, which the review replaces when it lands. In the
  comments that call returned, a standing stamp with no review means **missing**, and
  neither means **not run**. An expected source with no review is **missing**.
- **Whether the automated reviews were addressed** — from the threads and comments that
  call returned. A finding is **addressed** when its thread is resolved or its latest reply
  is the PR author's, and for a finding in a PR comment, when a later comment of the
  author's quotes or links it; any other is **open**. The author's reply is their decision
  on the finding: read it as the record, and do not re-triage the findings yourself.
- **Screenshots** — download each `user-attachments` image from the description into the
  scratchpad and look at it:
  `${CLAUDE_PLUGIN_ROOT}/agent-scripts/fetch-attachment.sh <url> <scratchpad>/shot1.jpg`.
  It sends the gh token only to GitHub's attachment host, and refuses any other URL.
  Judge it against the criteria, not against the caption.

## Vote

Launch the two through the **Agent tool**, in one message so they run at once, and
**wait for both to return** before writing the page — the Agent tool returns when the
work is launched, not when it is done. **Pass none of them a model**; each pins its own.

| Agent | Give it |
|---|---|
| `review:criteria-reviewer` | the PR number and its linked issue's number |
| `review:stakes-reviewer` | **the PR number alone**, with the repository and remote below — anything more in its message voids its vote |

**Where the caller named the PR's repository and the remote that holds it, give both to
every agent as well**, as `repo <owner/name>, remote <name>` — *Posted* always does.

Each agent states what it must never read; that blindness is the point of asking it.

Read each one's vote:

- **`criteria-reviewer`, `stakes-reviewer`** — their `**Vote:**` line, and for investigate,
  the reasons and where they point.
- **An agent that failed, or handed back nothing a vote can be read from, votes
  investigate**, its reason that the pass failed and why. A missing judgment is never a
  silent pass.

**The advice is requires investigation when any one vote is investigate, and trust
automation otherwise.** Nothing else moves it — not CI, not Copilot, not the evidence, not
the probe.

## Verify cheaply

Where a claim can be checked by reading code — a comment saying input is sanitized, a guard
said to cover a path — read it and say it holds or doesn't. Where it can only be settled by
running the app, tag it `[suspected-from-code]` and give it a walkthrough step. Cite
`file:line` at the PR's HEAD, not at `main`.

## Probe

Settle a suspicion by running the app — outside *Posted*, which probes nothing and leaves
every suspicion its walkthrough step. The probe is a step that needs the worktree's server,
so it boots one for the probe and stops it when the probe is done — load, through the Skill tool, the skill that
boots a worktree's server. Where that skill, or the one below that makes a worktree, is not
installed, the probe is unavailable, naming which.

**Probe only what is still suspected:** each `[suspected-from-code]` finding — the
`criteria-reviewer`'s and *Verify cheaply*'s — that the author's screenshots don't already
settle. If none are left, skip this section.

**Boot the PR's head once**, for every suspicion, in a review worktree of its own beside your
work, so its head runs without disturbing yours. Reuse a `pr-<n>-review` worktree already on
disk only when its HEAD is the PR's `headRefOid` and `git status` is clean; otherwise the
probe is unavailable, naming which, because screenshots of an older revision are evidence
about a PR that no longer exists. With none on disk, make it:

1. `git fetch origin pull/<n>/head:pr-<n>-review`
2. Load, through the Skill tool, the skill that makes a worktree on a named branch with a given checkout:
   `<branch>` `pr-<n>-review`,
   the checkout `git checkout pr-<n>-review`; step 1 is its fetch. Its `<worktree>` is
   `<path>` below.
3. **Skip any base check.** A review branch is the PR's head and is meant to sit where its
   author left it; a rebase would review a commit the PR does not have.

Then make its server answer as that server skill says, passing the `stop` line, and give the URL it
reports. Stop every server the probe booted, its own and the base's below, with that
skill's `stop` call once the last
suspicion is settled, however the probe ended; a `still-answering` or `stop-failed` record
is a line for the reviewer.

**If it answers**, exercise each suspicion against it and capture what the page shows,
**locally only** — nothing reaches GitHub before *Post to the author*'s yes. Load, through
the Skill tool, the skill that captures screenshots of a change's visible effect, and
ask it for local images only, uploading nothing, at the URL the server reported, telling
it to boot none of its own. Only a capture skill the project itself ships counts: a
general browser- or app-driving skill the session happens to have is not one, and no
capture uses the person's own signed-in browser session unless the project's skill says
it may. Read each image before using it: an error page or a sign-in form shows nothing.
With no such skill in the session, or only a general one, the probe is unavailable for
want of a capture path. Each suspicion is then:

- **Reproduced** — a Probe row, its screenshot named, with a drafted author comment.
- **Cleared** — a Probe row as cleared, its screenshot named.
- **Inconclusive** — the capture cannot show it. It keeps its walkthrough step.

**The probe reports; it does not vote.** A reproduction is the strongest thing on the page,
so write it where the reader cannot miss it.

**If it does not answer**, decide once whose failure it is, because only one the PR causes
is the author's:

- **Try the base** for any boot failure — `not-answering`, `not-started`, a migration, build
  or seed error — even in a file the diff changes, since an existing step can fail for want
  of the reviewer's credentials. Make a `pr-<n>-base` worktree from `origin/<baseRefName>`,
  the PR's own target, made the same way, with `<branch>`
  `pr-<n>-base` and the checkout `git checkout --no-track -B pr-<n>-base origin/<baseRefName>`,
  and make its server answer the same way — never in the main checkout, which is the reviewer's
  own work.
- **The PR's** — the base boots where the PR did not. One Probe row, quoting the failing
  step, with a drafted author comment.
- **Probe unavailable** — the base fails too, or the record is `no-remove` or `no-stop`, or there is no
  server or capture path. A line for the reviewer only: no row, no author comment, and
  every suspicion keeps its walkthrough step.

**Author comments are drafts**, each framed as *A colleague's PR* frames a question, under
**Author comments** on the page. On a colleague's PR they are exactly the lines *Post to
the author* would send, and nothing is sent unless the reviewer says yes there. On the
caller's own PR they stay drafts on the page: posting there covers screenshots only.

**Leave the worktrees standing.** The reviewer may want them as a sandbox across sessions,
so removing them is their call. Ask about `pr-<n>-review`, and `pr-<n>-base` if one was
made — unless no skill that reclaims a worktree is installed, which skips this offer:

> "Review worktree `pr-<n>-review` is still on disk. Remove it, or keep it?"

Removing a worktree is a person's call: it can lose work nobody pushed. On yes, load, through the Skill tool, the skill that
reclaims a worktree, handing on their yes. Expect the reclaim to **keep** the branch and say so, since a branch
is deleted only where GitHub accounts for its tip; the reviewer deletes it once finished
with the review.

## A colleague's PR

Outside *Posted* only — it drafts no questions. **Whose PR is it?** Compare its author with
the login *Gather* read. A login that cannot be resolved counts as a colleague's, because the
wrong answer on that side is a question left undrafted rather than a comment on someone
else's work.

On a colleague's PR the pass is unchanged; only the addressee differs — the author, who is
the subject-matter expert.

- **Every finding the reviewer may raise with the author is drafted as a question** under
  **Author comments** — each investigate reason, each `[suspected-from-code]` finding the
  probe did not clear, and each the probe reproduced. A question leaves the author room to
  acknowledge it, defer it as out of scope, or ignore it; state a defect plainly only where
  it is a degenerate case they genuinely should fix. Each question is one line:
  `` `path:line` — <question> `` where the finding has a location; one with none (a boot
  failure, say) starts with what failed instead. No greeting, no summary of the PR, no
  hedging, no second sentence.
- **Hold to the PR's intent** — its description and the criteria of the issue it closes. A
  concern outside it is at most a one-line question: a mature codebase has latent problems,
  and raising them here drowns the ones that matter.
- **Never fact-check the author's setup** or invent a click path beside theirs. An error in
  their setup is the reviewer's to work around quietly, not to pin on them.
- **Never answer or apply the PR's review comments**: that edits and pushes the
  branch — the rule at the top of this skill still holds.

## Template

```markdown
**Advice:** <trust automation | requires investigation> — #<pr> <title>
<one line: what each agent judged and why none asked for a look | <n> reasons, in the votes below>

| Agent | Vote | Why | Where to look |
|---|---|---|---|
| criteria-reviewer | trust automation / investigate | <its reason, or —> | <`path:line`, criterion, or —> |
| stakes-reviewer | … | … | <`path:line`, the trigger quoted, the migration, or —> |

**To settle it:**

1. <where: the page and URL in the running app, else the `path:line` or criterion> — <what to do> — <what you see if it is unfounded> → settles <reason or finding>

<author> · <+adds/−dels> · HEAD `<sha>` · CI <green | red | pending> · Fixes #<issue>
<only if a probe was unavailable: "Probe unavailable — <reason>">

## Criteria — criteria-reviewer

<its comment, as handed back, without the marker line>

## Stakes — stakes-reviewer

<its report, as handed back>

## Probe

| # | Suspicion | Outcome | Screenshot |
|---|---|---|---|
| 1 | <the suspicion, and whose> | reproduced / cleared / inconclusive / the PR's boot failure | <path, or —> |

---

**Non-voting context** — informs the reader; never changes the advice.

## Gist

<2–4 sentences>

<optional: one diff-sketch, call tree, or file tree>

## Description Check

- **Unstated:** <behaviour the code changes that the description does not mention>
- **Unsupported:** <a description claim the code or evidence does not back>
- **Out of scope:** <changes the issue did not ask for>
- **Checked, holds:** <a claim you verified>

## Evidence — <Strong | Adequate | Weak | None>

**Screenshots: <grade>** · <n> images
<one line per gap>

**Specs: <grade>** · <passing at HEAD | failing | not run>
<one line per criterion with no load-bearing spec>

## Automated Reviews

| Reviewer | Latest review | Findings | Addressed | At HEAD? |
|---|---|---|---|---|
| <each expected source> | `<sha>`, or missing | <n> | <n addressed / n open> | yes / no |

<one line per open finding>
<each source that did not run: "<source>: not run">

## Author comments

1. <one line per question — per reproduced suspicion or boot failure the probe found to be the PR's, and on a colleague's PR per finding *A colleague's PR* names — on a colleague's PR, word for word what *Post to the author* posts>

---

<sub>kit commit `<the kit commit, as *Output* resolves it>` (unconfirmed)</sub>
```

## Sections

Skip preambles and keep prose brief. Write for a reviewer who reads only the advice and the
votes table. Use the domain's nouns from `docs/Dictionary-of-Nomenclature.md`. Drop a bullet,
row or section that has nothing in it rather than writing "none" in each — the Probe section
included, when nothing was probed.

### Advice

**The first line is the advice** — no title above it, and the PR's details below the
votes — and every investigate reason sits in the votes table with the agent it came from,
followed by the walkthrough steps that settle it. With trust automation, say in one line
what each agent judged, so a reviewer who reads only that line knows what the automation was
trusted on. "Looks fine" is not a why.

### Walkthrough steps

They sit in the advice, under **To settle it:**, because a reviewer who stops at the votes
is the one who needs them, and every step exists to settle a vote or a suspicion. Write:

- **One step for each investigate reason** in the votes table, naming it, and one for each
  `[suspected-from-code]` finding the probe did not settle.
- **Each step as specific as the review can make it** — where to go (the page and URL in
  the running app, the worktree's address where the project declares one, else the
  `path:line` or criterion the reason points at), what to do there, and what the reviewer
  sees if the reason is unfounded. A reason the running app cannot settle — a failed
  agent — gets a step saying what to read and which answer settles it.

When the advice is trust automation and nothing is suspected, write no walkthrough steps
and no **To settle it:** line; the votes table runs straight into the details line.

To walk the steps on their own PR that closes an issue, the user starts the skill that walks
a person through a branch's issue in the running app, where one is installed. On a
colleague's PR, one that closes no issue, or with no such skill, they walk the steps
directly in the review worktree, since that walk needs an issue and writes to it. Name the
way and pause, never invoke.

### The agents' sections

Each as it was handed back, under its own heading, marker line dropped. Do not summarise,
re-rate, or reconcile them: two judgments reached apart are the point, and an edit here
puts back the single judge the votes replaced. Where two disagree, both stand.

### Gist

Name the core data structure, payload, or migration — or say there is none. If the change is
mostly UX, name the objective. A visual only when it makes the point faster than prose: a
`diff` sketch of the methods that changed, or a call tree.

### Description Check

Compare the description and code comments with what the diff does. The unstated change is
the most valuable finding here: a behaviour change the description never mentions is the one
a reviewer cannot know to look for.

### Evidence

Grade screenshots and specs separately; the heading takes the lower.

- **Strong** — every criterion proven: a screenshot for each visible one, a load-bearing spec
  for each behavioural one, passing at HEAD.
- **Adequate** — the key criteria proven; each gap named and low-risk.
- **Weak** — a key criterion unproven, screenshots that don't match the criteria, or specs
  that only pass: nothing would fail if the criterion broke.
- **None** — no screenshots on a UX change, or no specs on a behaviour change.

A non-visual change grades Screenshots `n/a`, not None. A spec is load-bearing when it would
fail if the criterion broke — when the call is close, consult the project's load-bearing
tests skill — load, through the Skill tool, the skill that resolves the design skills a project configures — or judge it yourself where none is configured.

### Automated Reviews

For each expected reviewer, count its findings and how many are addressed or open, as
*Gather* reads them. A finding the author declined stays declined, with their reason, rather
than being judged again; a reply saying it was fixed is a claim — confirm it in the diff,
and say so where the fix is not there. List each open finding. Say whether each expected
reviewer's latest review saw HEAD.

## Output

Read the `## Review output` section of the project's rules — a section headed
`## Visual PR and review output` is the same section, read the same way:

```markdown
## Review output
- Format: page (the .md is always kept)
- Location: docs/reviews/pr-<n>/
```

- **Format** — how the review is shown: `document`, the Markdown review only, or `page`,
  also rendered as an HTML preview beside it; `document` when the section does not say. The
  older values are the same choices: `markdown` is `document`, `html` is `page`. Always
  write `review.md`. With `page`, also render `review.html` beside it:
  `python3 -I <this skill's base directory>/scripts/render_html.py <location>/review.md --pr <n>`.
  On macOS that command opens the preview itself, so do not open it again; elsewhere, open
  the path it prints. `--pr` leads the browser tab's title with the PR number, so several
  open reviews tell apart.
- **Location** — the project's review output directory — load, through the Skill tool, the skill that
  resolves the kit's working files — with `<n>` the PR number.
  It must resolve inside a project directory, never the monorepo root.

A missing section is not a question: ask nothing.

**The page always ends on the kit commit**, the one line that names which copy of the kit
wrote it. Take it from `git -C "${CLAUDE_PLUGIN_ROOT}" rev-parse HEAD` — the commit the kit
was merged at — and write it verbatim, or `unknown` where git cannot answer; the page is
written anyway, stamp and all. The stamp is unconfirmed, and says so: a copy with no `.git`
of its own reports whatever repository encloses it, so the developer reading the page
confirms it. The HTML preview renders from the Markdown, so it ends on the same line.

Then relay the advice line and each investigate reason in chat, one line each with the agent it came from, and the file path. Don't repeat the page. Put no hold on the PR, whatever the advice: the person decides whether to hold it after reading the page.

### Post to the author

What it would post: the screenshots of every suspicion the probe reproduced or cleared,
and on a colleague's PR the **Author comments** lines. With nothing to post, ask nothing.
Otherwise ask once, naming what it would post with counts and dropping a half that is zero:

> "Post 3 questions and 2 screenshots on #<n>?"

The default is no, and on no nothing reaches GitHub. On yes, post exactly one comment with
`gh pr comment`, never `gh pr review`:

- **On a colleague's PR** — first line `<!-- kit-author-questions -->`, then the numbered
  questions copied verbatim from the page, then each screenshot on a line of its own with a
  one-line caption naming the suspicion it reproduced or cleared. It carries no
  `<!-- claude-pr-review -->` marker, which marks the PR's Claude review and this is not
  one, and no `<!-- kit-probe -->`.
- **On the caller's own PR** — the screenshots only, each captioned the same way, in a
  comment whose first line is `<!-- kit-probe -->`.

Reference each image by its local path and attach every one with the post — `gh` uploads
each one and rewrites its reference. In a repo other than the session's, load, through the
Skill tool, the skill that governs writing text into another repo.

```
gh pr comment <n> --body-file <the comment> --attach <image> [--attach <image> …]
```

Leave out unavailable probes. If the post fails, or an image's reference comes back
unrewritten, give the person the local paths, and the question lines to paste.

## Posted

The review of the caller's own PR, posted as the PR's comment, which is the PR's Claude
review: the review of a PR the session just opened, or the review a person asks to have
posted on their own PR's current head, whoever opened it. It runs in the caller's own
session. A re-run stamps and posts a new comment, and the latest one is the PR's Claude
review. What changes:

- **The repository and remote are the session's own**: the repository `gh repo view`
  gives, and the git remote that names it — `origin` where it does, else the first remote
  that does. Where no remote names it, post nothing, stamp nothing, and say why: a vote
  on refs no remote serves would be advice taken on other refs.
- **Gather only what the votes need**: `gh pr view <n> --repo <repo> --json number,title,author,headRefName,headRefOid,closingIssuesReferences`,
  for the author, the title, the branch the comment names, the head the votes judge, and
  the issue `criteria-reviewer` is given. The non-voting context is not written — none of
  it moves the advice, and at PR open no automated review exists to report on.
- **Only on the caller's own PR.** Compare its author with `gh api user -q .login`. On
  anyone else's, or where the login cannot be resolved, post nothing, stamp nothing, and
  say to review it in a session instead, as the rest of this skill does.
- **Stamp the PR before the votes launch**, and keep the comment id it returns:

  ```bash
  gh api --method POST repos/<repo>/issues/<n>/comments --jq .id -f body='<!-- claude-pr-review-started -->
  The Claude review of this PR is running. This comment is replaced by the review when it lands.'
  ```

  The stamp is what lets a later review tell a Claude review that started and never
  landed — **missing** — from one never run. One that fails to post does not stop the
  review.
- **Vote exactly as *Vote* says**, naming the repository and remote to both agents, and
  wait for both. A session that ends before both return posts nothing, and leaves the
  stamp standing: a later review reads that review as missing, which is what happened.
- **Then read `headRefOid` again.** Each agent resolves the head for itself, so a push
  while they ran can leave the votes judging different revisions. If it moved since
  Gather, the advice is requires investigation, its reason that the head moved from
  `<gathered sha>` to `<new sha>` while the votes ran. The heading names the gathered SHA
  either way.
- **No probe, no page, and no question.** Do not write the page, render it, or ask about
  screenshots.
- **Write the comment to a file in the scratchpad, then replace the stamp with it**:
  `gh api --method PATCH repos/<repo>/issues/comments/<stamp id> -F body=@<file>`. If the
  stamp never posted or the edit fails, post it as a comment of its own:
  `gh pr comment <n> --repo <repo> --body-file <file>`. Say in chat that it posted, or
  why it did not. The file opens on the marker line — no preamble before it and no fence
  around it — because the review is found by the comment's first characters, as
  *Gather* finds it.

The comment is *Template* from the **Advice** line through the Stakes section, without
the walkthrough steps, the details line under the table and the Probe section, framed and
extended like this:

```markdown
<!-- claude-pr-review -->
## Automated review — two votes on `<head sha>`

<Template's Advice line, its one line, and the votes table>

### Inline findings
- **`<path>:<line>`** — (<agent>) <`[confirmed]` | `[suspected-from-code]` | `investigate`> — <the finding or reason>

### General notes
- (<agent>) <a finding or investigate reason that names no line>

<Template's two agent sections>

---
<sub>Posted via <who asked for it: the session that opened the PR, or a person's re-run> · branch `<the PR's head branch>` · kit commit `<the kit commit, as *Output* resolves it>` (unconfirmed) · <UTC time, as `date -u +%FT%TZ` gives it></sub>
```

**The comment ends on that provenance line**, and nothing follows it. Its kit commit is
taken by *Output*'s rule, `unknown` where git cannot answer, and is unconfirmed as the
page's is. It names no model and no sign-in.

**`### Inline findings` is what the author addresses.** Put there every finding and
every investigate reason, from both agents, that names a `path:line` at the head, in
exactly that bullet shape, so each one reads against its place in the diff. One with no
line goes under `### General notes`. Drop either heading when nothing is under it.

**The marker line comes first, and no other marker follows it.** Drop every agent's own
marker line: a second marker in this comment would read as a comment posted on its own.

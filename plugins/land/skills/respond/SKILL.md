---
name: respond
description: Answer the review comments on the person's own pull request — every unresolved, unanswered review thread, review body and PR comment, whoever left it, a person or a bot — by applying each against the code, declining it with a one-line reason, or answering its question; then run the tests related to the change, commit, push, and reply on each comment naming the commit that settled it. Use when a person asks to address, respond to, answer, fix or work through the review comments or feedback on their PR, optionally naming it by number or URL. Not to review, assess or triage a pull request, and not for someone else's PR.
license: MIT — Copyright (c) 2026 Ron Ranauro, https://github.com/rranauro/software-create-kit
---

# Respond to review comments

A mechanical pass over the review comments on the person's own pull request:
read them, decide each against the code, make the changes, run the tests that
cover them, push, and reply. It decides without asking — the summary at the end
lists every decision, so the person can overturn any of them.

It does only that. It never arms auto-merge, adds or removes a label, files an
issue, posts a comment that is not a reply, edits the PR's title or body,
resolves a thread, waits for a review that has not arrived, or writes to any
repository but the PR's own. Each of those is a decision about the PR, not an
answer to a comment, and stays with the person.

## 1. Read the PR

The PR is the one the person named, by number or URL; with none, the current
branch's.

```
gh pr view <pr> --json number,url,author,headRefName,headRepository,headRepositoryOwner,baseRefName,state
gh api user -q .login
```

- **Only the person's own PR.** Where its `author.login` is not the login
  `gh api user` returned, stop and say so: answering a review is the author's
  to do, and these replies would go out under the person's name on someone
  else's work.
- **A closed or merged PR** has nothing left to change: stop and say so.
- **Work on its head branch, in a checkout that can push to it.** First
  `git status --porcelain`: anything listed is someone's uncommitted work, and
  moving the branch under it is not this skill's call, so stop and say which
  files are in the way. Then, if the session is not on `headRefName`, check it
  out with `gh pr checkout <pr>`. A branch that cannot be pushed to — a fork
  the person cannot write to, a protected branch — means nothing this pass
  makes can reach the PR: stop and say why before changing anything.
- **Start from the PR's head, with nothing of its own unpushed.** `git fetch`,
  then `git rev-list --left-right --count @{upstream}...HEAD`, which gives how
  far the local branch is behind and ahead of the PR's remote head:
  - **Behind only:** `git merge --ff-only @{upstream}`.
  - **Ahead only:** commits here the PR does not have — a previous run's push that
    was rejected, say. List them (`git log --oneline @{upstream}..HEAD`) and
    push them with plain `git push` before going on, so a comment they already
    applied is not declined as unaddressed. A rejected push stops the run,
    with the reason.
  - **Both:** the branch has diverged from the PR. Stop and say so; reconciling
    the two is the person's call.
  - **No upstream** set for the branch: stop and say so, naming the remote
    branch it should track.

Read the change once with `gh pr diff <pr>`; most comments settle against it.

## 2. Collect the comments

Three places hold them. Fetch all three, whatever the author — people,
Copilot, a Claude review, any other bot.

**Inline review threads**, with whether each is resolved — the REST endpoint
does not say:

```
gh api graphql --paginate -F owner=<owner> -F repo=<repo> -F number=<n> -f query='
query($owner: String!, $repo: String!, $number: Int!, $endCursor: String) {
  repository(owner: $owner, name: $repo) {
    pullRequest(number: $number) {
      reviewThreads(first: 100, after: $endCursor) {
        pageInfo { hasNextPage endCursor }
        nodes {
          isResolved path line
          comments(first: 100) { nodes { databaseId author { login } body createdAt } }
        }
      }
    }
  }
}'
```

**Review bodies** — the summary a reviewer writes when submitting a review:
`gh api --paginate repos/<owner>/<repo>/pulls/<n>/reviews`, keeping those with
a non-empty `body`.

**Conversation comments** on the PR:
`gh api --paginate repos/<owner>/<repo>/issues/<n>/comments`.

`--paginate` matters on each: one page holds thirty, and a busy PR has more.

**Skip:**

- a resolved thread;
- a thread whose latest comment is a reply by the PR's author — it has been
  answered;
- a comment by the PR's author that answers another: a reply in a thread, or a
  comment or review body that quotes or links an earlier comment. These
  replies, this skill's own from an earlier run among them, are answers, not
  review;
- a review body or conversation comment the author has already answered — a
  later comment of theirs that quotes it or links to it;
- a comment that asks, finds and requests nothing: a status stamp, an approval
  with no text beyond it, a CI or coverage summary, a bot's notice that it ran.

Anything else the author's own account posted is collected like any other
comment: a review tool that runs under the author's login posts its findings
there, and they are review, not answers.

What is left is the work. If nothing is left, say so — naming how many were
skipped, and why — and stop.

## 3. Decide each one

Read the code each comment is about, not only the hunk, and decide:

- **Apply** it, when it is right about this code and the change it asks for
  belongs in this PR.
- **Decline** it, with a reason that fits on one line: it is mistaken, already
  handled, outside what this PR changes, or would make the code worse.
- **Answer** it, when it asks a question rather than for a change.

A comment that lists several findings — a review body, a review tool's
comment — is decided finding by finding, and its one reply gives a line per
finding. Several comments about the same change — two reviewers on one line, a
review body repeating an inline note — are decided once, and each still gets
its own reply. A comment that cannot be settled from the code — a product or wording
call only the person can make — is declined with that as its reason, so the
person sees it in the summary and can take it up.

## 4. Make the changes

Make each applied change as narrowly as the comment asks. Nothing adjacent: a
fix the comment did not ask for is a change no reviewer saw.

## 5. Run the related tests

The project's instructions say how its tests run — `CLAUDE.md`, `AGENTS.md`,
the README, or a contributing guide. Find the tests that cover the files
changed and run those, not the whole suite; the PR's CI runs everything again
once it is pushed.

Nothing is pushed without its related tests passing:

- **A change whose tests fail**, and that cannot be fixed within what its
  comment asked, is reverted, and its comment declined with the failure as the
  reason.
- **A related test that cannot run** — a missing runtime, an unknown command —
  has not passed, so it is treated as failing: the change is reverted and its
  comment declined, naming what could not run.
- **No related test found** for a change is different: nothing failed, so the
  change is kept and pushed, and the summary names it as untested.

## 6. Commit, push, reply

**Commit** each applied comment on its own where practical, so each reply can
name its commit; comments decided together share one. Stage the changed files
by name. The message says what changed and which comment asked for it.

**Push** with plain `git push` — never `--force`. If it is rejected, stop: post
no reply, and report the local commits and the error. A reply naming a commit
the remote does not have points the reviewer at nothing.

**Reply** on every comment from step 2 that was not skipped, only after the
push succeeds:

- **An inline thread:** reply to the thread's first comment —
  `gh api repos/<owner>/<repo>/pulls/<n>/comments/<databaseId>/replies -f body='<reply>'`.
  GitHub accepts a reply only to a thread's first comment.
- **A review body or conversation comment:** one `gh pr comment <pr> --body '<reply>'`
  each, opening with a `>` quote of the line it answers, since a conversation
  comment has no thread to sit in.

Each reply is one line where one will do — one per finding, where the comment
listed several:

- `Applied in <short sha>: <what changed>.`
- `Not applied: <reason>.`
- the answer to the question.

## Report

End in the chat with one line per comment, or per finding of a comment that
listed several: who left it, where, and what was
decided — applied (with the commit), declined (with the reason), or answered.
Then name the tests run and their result, any change with no related test,
anything that could not run, any reply that failed to post, and the counts and
reasons for what step 2 skipped.

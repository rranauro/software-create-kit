---
name: ticket-artifacts
description: Where a ticket's artifacts — a plan, a walkthrough or an assumptions record — are stored and how each is found again — one marked comment on the issue, the only copy — and the format of an assumptions item. Use whenever a command or agent writes or looks for one of those artifacts.
license: MIT — Copyright (c) 2026 Ron Ranauro, https://github.com/rranauro/software-create-kit
---

# Ticket Artifacts

Three artifacts in this suite outlive the session that produced them: the
**plan**, the **walkthrough** that verifies the result, and the
**assumptions** record of every choice an agent made without a person. All
three are stored and recovered the same way, so a fresh clone or a
reclaimed worktree loses none of them, and there is never a second copy to
disagree with the first.

This skill is the one rule. **An artifact about an issue is stored on the issue,**
and only there — no local file mirrors it.

## The store

One comment per kind, on the issue, opened by a marker on its own first line:

```
<!-- kit-artifact: plan -->
```

`plan`, `walkthrough` and `assumptions` are the kinds. Another would
need a reason — the point of a fixed vocabulary is that a reader can enumerate
what an issue carries without knowing which command wrote it. `assumptions` had
one: it is the one record every agent on a run appends to, and the agent that
verifies a built ticket and the person read the uncertainties on the ticket before any PR exists.

**Update the comment in place; never post a second one of the same kind.** Find
it with `gh issue view <n> --json comments`, match the marker, and edit by id,
feeding the body on stdin so no body file is written:

```
gh api --method PATCH repos/{owner}/{repo}/issues/comments/<id> -F body=@- <<'EOF'
<!-- kit-artifact: plan -->
…
EOF
```

`-F` with `@-` reads the value from stdin; `-f` would send the literal text
`@-`. Post the first one the same way, with `gh issue comment <n> --body-file -`.

An issue accumulating three superseded plans is worse than no plan, because the
reader has to date them before they can trust one. Rewriting is also what makes
the "which copy is newer" question disappear: there is one copy.

**`assumptions` is appended to, never rewritten.** Read the marked comment, add
the new items after the last one, and PATCH the whole body back in place; post
it the first time, marker first. Still one comment per issue. An earlier item is
another agent's record of a choice the person has not yet seen, so dropping or
rewording one loses it.

**No issue, no artifact.** Every caller has an issue to write to — a ticket's
plan is designed for its issue, never without one. Write nothing anywhere else in its place.

**The cost accepted is that an artifact is not readable offline.** One copy
means no second place for a plan to be stale or missing; reading it needs the
network.

## The read

1. **The marked comment.** Fetch the issue's comments and take the body under
   the marker.
2. **Else nothing.** Absence is a real answer — a lead treats it as "no
   settled approach yet" and has the plan designed. Do not synthesize an
   artifact from the issue body to fill the gap.

A fresh clone, a removed worktree, a scheduled run on a machine that has never
seen this repo, a second developer — each reads the same copy.

## What the artifact contains

Owned by whoever writes it — the agent that designs the ticket for the plan, the
walk in the running app for the walkthrough. This skill
owns where each goes and how it is found, and the assumptions item, which no one
writer owns because several append to it. One thing crosses every kind: a
stored artifact is read by an agent that has none of the session it came from,
so it must name interfaces and behavior rather than file paths and line numbers. Concrete anchors rot, and the reader
pays for every one of them in verification.

In a repo other than the session's, load, through the Skill tool, the skill that governs writing text into
another repo, for the artifact's body.

### An assumptions item

An assumption is a question no rule settles, met by a piece with nobody to ask
— the agents that design and build a ticket, the prompts they
call, and the lead that takes a ticket to its PR write them. It took the option the plan
and criteria lean to and kept going; the item is how anyone finds out. Its
readers are the agent that verifies a built ticket, which checks the code against each one, and the
person reviewing, who rules on them before the PR merges.

Under the `<!-- kit-artifact: assumptions -->` marker, one Markdown list item per
assumption, on one line:

```markdown
- **designer** — <the question, one line> — took **<option taken>** over <the others>, because <what in the plan or criteria leans to it>.
```

Its readers rely on every part: the agent, so they know which pass decided;
the question; the option taken, which the agent that verifies a built ticket checks the code
against; the
options not taken, so the person can choose one instead; and the reason, so they
can tell a lean from a guess. An item missing one is a choice made silently.

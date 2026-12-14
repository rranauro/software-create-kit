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

`## Review sources`, `## Review triggers`, `## Review output`, `## Working files`.

A project whose rules still use the older heading `## Visual PR and review output`,
or the older `Format:` values `markdown` and `html`, keeps working: they read as
`## Review output`, `document` and `page`. Reviews already written stay under their
old file name, `visual-review.md`; the kit never moves them.

## Why it works this way

**Reviewing became the bottleneck.** Once construction got cheap, review was what
ate my time. GitHub is the substrate here, so the workflow automates that phase
where it can: Copilot reviews the PR the moment it opens, a Claude review
does too on every PR the kit opens, posted by the session that opened it.
Answering what they find is the author's, and a plugin of its own: which
reviewers comment on a PR is the project's choice, not the kit's.

**A bot review before a human one changes what humans do.** Findings verified
against the code land while the PR is still warm, so reviewers stop requesting
changes for things a bot would have caught and spend their attention on in-app
testing instead. Ask for the same review on any PR of your own — one the kit did
not open, or one whose HEAD moved enough that a second pass is worth it — and it
is posted there too.

**A review that distrusts its reviewers.** `review:reviewer`'s advice comes from
two votes, each in a fresh context and each blind to something: one judges the
diff against the ticket's criteria without the plan, the PR body or any other
review, the other judges what being wrong would cost without the PR's intent.
Neither can be talked round by the author's framing, and each reason to
investigate names the vote it came from.

## Vendored skills

`reviewer` derives from [Matt Pocock's suite](https://github.com/mattpocock/skills)
without tracking it, recorded as the plan plugin's
[Vendoring](../plan/README.md#vendoring) convention requires.

| Directory | Upstream | Recorded by |
|---|---|---|
| `reviewer` | mattpocock/skills `pr` | `metadata.credits` |

## Licence

MIT — see [LICENSE](../../LICENSE). The vendored skill carries its upstream's
notice too, as the plan plugin's
[Every piece names its author](../plan/README.md#every-piece-names-its-author)
and [Vendoring](../plan/README.md#vendoring) describe.

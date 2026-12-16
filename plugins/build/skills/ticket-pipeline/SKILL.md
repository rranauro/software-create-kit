---
name: ticket-pipeline
description: The kit's additions to a ticket or a set of tickets filed in a repository the kit works in — its GitHub tracker, the kind field and its label, the walkthrough ticket, the set's epic and the design offer — so the kit can build each one by its number. Use alongside the skill that drafts the ticket or cuts the set, from before the draft or the breakdown is shown for approval until the last ticket, and a set's epic, is filed. Never use it on its own to draft a ticket or break work into tickets.
license: MIT — Copyright (c) 2026 Ron Ranauro, https://github.com/rranauro/software-create-kit
---

# Ticket Pipeline

One skill drafts a ticket and another cuts a set into tickets; both are
portable and know nothing of the kit. This skill is what the kit adds
on top, in a repository the kit works in: where the tickets go, and the fields
its commands read. It drafts nothing itself. Run it beside whichever of the two
is doing the work, and follow it through until the last ticket, and a set's epic, is filed.

Every label below is a canonical name; read it in the project's spelling — load, through the Skill tool, the skill that
finds what a project's rules say.

## The kit's tracker

In a repository the kit works in, tickets go to that repository's GitHub issues,
filed with `gh`, unless the project's instructions declare another tracker.
This is the tracker a ticket skill finds when it looks for one an installed
workflow names. A project that declares another tracker has opted out of the
rest of this skill: the kit builds a ticket from GitHub issues only.

Every ticket, a single one included, gets its kind below. The rest of this
skill, from *The walkthrough ticket* on, is for a set.

## Kind

Give each ticket one more field — in the draft shown for approval, or in the
set's breakdown shown for approval:

- **Kind**: how its acceptance is asserted — exactly one, from the kinds and
  rules the kit's glossary (`GLOSSARY.md` *Ticket axes*) defines.

The person settles it with the draft or the rest of the breakdown. *Labels at
publish* puts it on the tickets, so nothing downstream has to re-derive it.

**The kind answers one question: can this ticket's acceptance be asserted
without a human eye?** No is `user-experience`. A subject label — `cli`,
`performance` — is not a kind and stacks freely beside it. **Where the project
has no label for the chosen kind**, the ticket carries none. **The kind does
not decide `kit-hold`**: whether the result is walked before it merges is
a person's to decide, whatever the kind.

## The walkthrough ticket, when the set needs one

A slice's acceptance criteria are asserted on the slice. What none of them can
assert is how the **composed** feature behaves — whether the steps connect,
whether it reads well, whether it is worth using — because that is not knowable
until the slices exist. Gating on it is not available: a gate needs a spec, and
this class of finding has none until the feature is built. The alternative left
is to detect it afterward, which needs a ticket to land on. Without one, the only
way to buy the look is to hold every slice for one verification at the end.

So cut it with the slices, before the breakdown is shown, as the last ticket in
the set.

**A set with any `user-experience` slice always gets one; do not ask.** That
slice's own acceptance is a look, and an unattended build cannot give one.
Filing holds no slice, so every slice merges with no person present; without a
walkthrough ticket, nothing is left to take the look. A slice with no kind
counts as `user-experience` here, as the glossary reads it.

**Every other set, ask once: does the composed behaviour have acceptance only a
person looking at it can assert?** Where every slice and their composition are
machine-assertable, there is no walkthrough ticket. That is the common case and
the default — do not cut one per set as a ritual, because an issue nobody needed
is an issue somebody has to close.

Where the set has a `user-experience` slice or the answer is yes, draft it as a
member of the set:

- **Blocked by every slice**, named in its prose "Blocked by" section, in
  the line *Naming its slices* below gives it, and as native links
  (*Linking its blockers*).
- **For a person, and carrying the kind whose acceptance is a look** —
  `ready-for-human` and `user-experience` in the canonical vocabulary. The two
  labels together are how `walkthrough-ticket.sh` tells this ticket from a
  user-experience slice.
- **Its acceptance is the walk itself**, not a list of outcomes — *walk the
  integrated feature and record what is wrong*. The findings do not exist until
  someone walks it, and criteria written here would be a guess at them.

Apply both labels when you publish it. Unlike the slices, **the design offer
never includes it**: design turns a specified ticket into a settled one by
storing a plan, and there is no approach to settle before anyone has looked.

**Write both of its exits into the body**, so whoever picks it up knows where it
goes:

- Nothing is wrong → close it.
- The walk found things → paste them into the body as a checklist. The issue is
  then a catch-all — unrelated outcomes, no single deliverable — and a person
  runs it with `/build:walk-ticket <n>` as one. One issue, two states, no second command.

`gh issue list --label ready-for-human` is how a person finds one waiting.

### Naming its slices

The slices' PRs ask `${CLAUDE_PLUGIN_ROOT}/agent-scripts/walkthrough-ticket.sh`
whether their set has a walkthrough ticket, so a slice is not held for a look
the walkthrough ticket will take. The script reads it from this line in the
walkthrough ticket's body, beside the prose:

```
<!-- kit-blocked-by: 101,102 -->
```

Issue numbers only, comma-separated, no `#`: every slice in the set. Prose
cannot carry it, since a bare `#123` appears in ordinary issue text all the
time. A ticket cannot cite a number that does not exist yet, so create every
issue first, collect the numbers, then edit the walkthrough ticket to add the
line. No other ticket carries it.

## Linking its blockers

The prose "Blocked by" section is for people; nothing reads it reliably, for
the reason the marker gives. So each issue it names is also a native GitHub
"blocked by" link on the ticket. Like the marker, a link needs both numbers,
so once every issue of the set is filed and the numbers are known, run, for
each ticket whose prose "Blocked by" names issues of the tracker:

```
${CLAUDE_PLUGIN_ROOT}/agent-scripts/blocking-links.sh <n> <blocker>...
```

The walkthrough ticket is one of them, its blockers every slice. Name exactly
the issues its prose names, so the links and the prose say the same thing. A
blocker no merge closes — `kit-blocked`, under *Labels at publish* — is not an
issue and gets no link. Make no native link or sub-issue while filing: the
script makes every link, once the numbers are known, and never takes one away.

The script prints a `refused:` line for each link GitHub would not add, naming
both issues, and exits non-zero. Tell the person each one, with both numbers,
before the set is called filed: an unreported refusal leaves a ticket that
looks unblocked to anything reading its links.

## The set's epic

Every set gets one epic, filed over its children, so the set can be found as
one piece of work and read back from one issue. Name it in the breakdown shown
for approval — its title, and the idea the set was cut from that it states — so
the person settles it with the rest. Where whatever cut the set files an epic
of its own, that one is the set's epic; file no second. Where the set is cut
from an issue already labelled `epic`, file no second either and leave that
issue untouched: the breakdown says so in place of a new epic, and once the set
is filed, tell the person, with the filed numbers, that its children are not
listed on that issue in the kit's form.

File it last: after every ticket of the set is created, the walkthrough
ticket's line above is added and the set's blockers are linked. Load, through the Skill tool, the skill that owns
an epic's form, and give it the children in dependency order — a blocker before
what it blocks — with the walkthrough ticket last where the set has one. The
epic carries no kind and is not part of the design offer: it has nothing to
build.

## Labels at publish

Apply each ticket's kind label as it is published — the kind the person
approved with the draft or the breakdown. The walkthrough ticket carries its
own labels, above. Put `kit-hold` on no slice: a hold is a person's
to set, not filing's (*Kind*), and a slice held for the look its set's
walkthrough ticket takes would never merge, since that ticket is blocked on it.
A blocker no merge will close — a credential, a vendor
account, a change in another repo, a decision still open — is written in the
prose "Blocked by" section, with `kit-blocked` on the issue and no link;
building a ticket by its number stops on a `kit-blocked` one and quotes the reason.

## The design offer, never a requirement

A published ticket has criteria but no plan. That is enough to start: the
out-of-scope section each ticket of a set carries is what lets the build judge
it, and building a ticket by its number launches the `designer` agent on one
that has no plan first.

So once the last ticket is filed, design is an offer, for a user who wants plans
stored while this conversation is still the most informed anyone will be about
these tickets. If they take it, launch the `designer` agent (`build:designer`)
with the issue number and the current checkout, one ticket at a time, each
finishing before the next. The designer starts in a fresh context with only the
issue and the checkout, so put what only this conversation knows and the issue
does not already say — the context, the alternatives rejected, the evidence —
into each launch prompt beside them. Launch them in dependency order — a
blocker's design constrains what its dependents can assume — and stop at the
frontier if the set is more than they want to spend on now. Declined, the set
is already finished.

The walkthrough ticket is not part of the offer — *The walkthrough ticket* says
why.

---
name: epic
description: The one form of an epic issue the kit files over a set of tickets it has already filed — the idea the set was cut from, its children listed under `## Children`, its label — and how a reader finds an epic's children again. Use whenever a command or skill files the epic over tickets it filed, or reads an epic's children. It drafts no ticket and cuts no set.
license: MIT — Copyright (c) 2026 Ron Ranauro, https://github.com/rranauro/software-create-kit
---

# Epic

Every set of tickets the kit cuts gets one epic: an issue that is a container
with no implementation of its own, filed over the set's children. Whatever cut
the set, the epic has this one form, so a reader finds any epic's children the
same way. The filer owns what goes in it — which idea the set was cut from, the
order its children come in, anything else its own process records on it. This
skill owns the form.

## The body

Two parts, in this order:

1. **The idea the set was cut from**, stated in prose: what the set, taken
   together, delivers. The filer says what that idea is; it is the one thing on
   the epic no child carries.
2. **A `## Children` heading**, and under it every child of the set as a bare
   `#123` reference, one per line, in the order the filer gives:

   ```markdown
   ## Children

   #101
   #102
   #103
   ```

No checkbox beside a child. The tracker renders each reference's open or closed
state, so the list stays accurate on its own; a checkbox would be a second
state, and nothing in the kit ticks one. Nothing else goes under the heading,
so that every bare reference there is a child and every child is there.

What the filer adds of its own goes in the body above the heading, or on the
issue as an artifact through the skill that stores a ticket's artifacts.

## Filing it

**File it after its children.** A ticket cannot cite a number that does not
exist yet, so every child is created first and its number collected; the epic
is then created with its list complete, in one write, rather than edited as
children land.

**Label it `epic`, read in the project's spelling** — load, through the Skill
tool, the skill that finds what a project's rules say. The label is the epic's
only one: it records the kind of the issue, and a child's labels stay on the
child. **Where the project has no `epic` label**, or says it does not use one,
file the epic without it and tell the person so, in the same breath as the
epic's number. Never create the label to get past it.

One set, one epic. A filer whose own process already files an epic over the set
files that one in this form; the set gets no second.

## Reading it

An epic's children are the bare `#n` lines under its `## Children` heading, in
the order listed. Read them from there, and from nowhere else on the issue: a
`#n` in the prose above is a reference, not a child.

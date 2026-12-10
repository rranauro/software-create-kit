---
name: stop-ticket
description: Record a ticket a kit pass stops — before its PR exists, a marked comment on the issue and then the mark the project declares; after, a marked comment on the PR alone — so a person finds why and what would clear it. Use when a kit step stops a ticket or its pull request and records why; not to decide whether to stop.
user-invocable: false
license: MIT — Copyright (c) 2026 Ron Ranauro, https://github.com/rranauro/software-create-kit
---

# Stop a Ticket

A run that cannot go on stops its ticket, and records why where a person will
look. This is the one statement of how any kit pass records a ticket it stops.

**Before the PR exists:**

1. **Comment on the issue**, opening with `<!-- kit-stop -->` on its own first
   line. Then why the run stopped, the question that would let it go on — load,
   through the Skill tool, the skill that checks a question a pass puts to a
   person, and write the question as what it passes — and what would clear it:
   a person's answer, or something outside the ticket, such as a credential or
   a change in another repo. In a repo other than the session's, load, through
   the Skill tool, the skill that governs writing text into another repo.
2. **Then the mark the project declares, if any**, read from the project's
   rules — load, through the Skill tool, the skill that finds what a project's
   rules say: a `## Stopped tickets` section, or the project's own words under
   any heading — a label to apply, an assignee to set. Mark only
   once the comment has posted (`docs/labels.md`: the record, then the mark).
   A refused mark is reported, never skipped and never worked around; a
   comment that did not post means no mark, and the stop is reported as
   unrecorded. With nothing declared, the comment is the whole record.
3. **Leave the worktree and its commits in place.** The next run on the ticket
   resumes rather than rebuilds; a person who wants it gone reclaims it with
   `/build:worktree-reclaim <branch>`.

**After the PR exists**, the stop is a comment on the PR alone, opening with
`<!-- kit-stop -->` on its own first line, saying why the run stopped and what
would clear it. Nothing goes on the issue, and the PR stays in whatever state
the stopping step leaves it.

**Stop once.** A stop inside a skill you invoked is already recorded: carry
its reason into your own report and record nothing again. A second comment
says the same thing twice and leaves a reader dating two copies of one reason.

**Never remove a stop's mark.** Removing it is the person's statement that what
it waited on is cleared, and no run can verify that.

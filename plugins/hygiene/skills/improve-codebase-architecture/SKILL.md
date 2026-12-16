---
name: improve-codebase-architecture
description: Scan a codebase for misshapen objects and present them as a visual HTML report in the project's tmp directory, ranked strongest to weakest, then file the strongest as tickets under an epic, each carrying its kind and buildable by its number.
disable-model-invocation: true
license: MIT — Copyright (c) 2026 Matt Pocock (LICENSE); changes Copyright (c) 2026 Ron Ranauro, https://github.com/rranauro/software-create-kit
---

# Improve Codebase Architecture

Surface architectural friction across an area and propose **reshaping
opportunities** — refactors that turn a class a caller must open into one they
can read from the call site. The aim is legibility for whoever plans the next
change, human or agent.

**The report is the survey, and the survey is most of the value.** A run that
produces a ranked report has succeeded. This command surveys; it does not
design, and it does not need the user to pick anything for the run to have been
worth it. Its `Strong` band goes on to become tickets — §5, a local addition.

This command is _informed_ by the project's domain model and built on the
project's own design vocabulary:

- Invoke the **codebase design** skill the project configures for the axis:
  the properties of a well-shaped object, the counts that fire when one isn't,
  and the list of what is **not** a finding. To find which one, load, through
  the Skill tool, the skill that resolves the design skills a project
  configures. Its vocabulary and its counts are the report's words: use them as
  defined there, and none of the words it says to avoid. A report whose nouns
  drift gives its reader nothing checkable.
- Invoke the project's **placement** skill, resolved the same way, when a
  candidate's *owner* is in question — whether behavior belongs on the model,
  in a domain object, or in a service. Used as a filter here, not as a design
  step.
- A role with nothing configured is your own judgment on the same question,
  and the report's header says which roles were.
- The domain language in `GLOSSARY.md` names the concepts; ADRs in `docs/adr/`
  record decisions this command should not re-litigate.

`GLOSSARY.md`, `docs/adr/` and `tmp/` in this skill and its report format are
the defaults: the first two mean where the project's glossary and ADRs live
for this project, `tmp/` the project's temporary directory.

Those two skills supply vocabulary and checks, not a procedure. Keep the survey
at survey altitude: a candidate is a *direction* worth a day of someone's
attention, not a designed class.

## Process

### 1. Explore

**Scope before you scan — YAGNI.** Reshaping a class pays off by making future
changes to it easier, so put extra weight on the parts of the codebase that have
recently changed. Decide *where* to look before you look:

- If the user named a direction — a model, a subsystem, a pain point — take it,
  and skip the inference below.
- Otherwise, walk back a good stretch of the commit history (`git log --oneline`)
  to find the codebase's hot spots — the files and areas that keep coming up —
  and let those paths pull your attention first. If the changes are scattered
  with no clear hot spot, widen the net.

Read the project's domain glossary (`GLOSSARY.md`) and any ADRs in the area
you're touching first.

Then spawn sub-agents to walk the codebase. Look for every count the
codebase-design skill defines, applied as it defines them, because each one
either fires or doesn't and carries a file and a line. Hand each sub-agent the
counts themselves rather than a summary of them — or, with none configured, the
counts you will apply, each stated once in your own words.

One count needs a different read. **The keyed lookup handed out raw** fires at
the call site, not the producer, so a sub-agent reading only the class that
returns the hash will miss it.

Cast wide here. Cheap counts over a large surface is what makes the report worth
reading; a scan that returns two candidates has under-searched.

### 2. Filter and rank

Every count is a lead, not a finding. Three gates, applied in order, and then
the ranking.

**The deletion test.** Imagine the object gone. If the complexity reappears at
every caller it earns its place; if it vanishes, it was a pass-through.

**Name the caller it costs, or the change it makes harder.** Friction that can
name neither is not a finding and does not reach the report. This is the closer
that settles a candidate, and it is also what its card leads with.

**Then name its reach** — the entry points that get to the candidate.
The skill that checks a question a pass puts to a person defines the term and
owns the walk that establishes it — load it through the Skill tool;
`GLOSSARY.md` carries the vocabulary. The report is put to a person to choose
from, and the symbol above does not tell them which ways into the application
are in play, which is the altitude the ranking is judged at.

**Reach never discards a candidate.** Where the walk finds nothing, say that you
searched and could not determine it, and what you searched — that is a valid
answer and usually names the defect, because something nothing statically
declares reaching is reached some other way. The cost above is a filter; the
reach is disclosure, and a candidate dropped for an undeterminable reach would
be this scan withholding the finding that mattered most.

**Never weight the entry points.** Listing them is the whole of the evidence.
Whether any is travelled is the reader's to say, and a candidate ranked up for
sitting on a "critical path" has asserted what the walk cannot establish.

**Discard, don't weaken, anything on the not-a-finding list** — what the
codebase-design skill says is not a finding, its exclusions for front-end
modules included. Apply every entry there as written. They are this scan's characteristic false positives,
and this codebase's conventions positively require several of them. A candidate
whose only support is one of those is not a weaker candidate; it is not a
candidate.

Two lightweight placement questions decide how a survivor is *framed*, and
neither is a design pass:

- **Does the app already derive this?** (The placement skill's check of what
  the system already knows.) If
  so, the candidate is "reuse the existing derivation" — name it, and say so on
  the card.
- **Does this want an owner rather than a new class?** (Its check of where the
  behavior lives.) Fold onto the
  model, inline, or delete belongs on the card ahead of "extract" whenever it
  fits. The lowest-value candidate in any report is one that relocates a file.

**Then rank, strongest to weakest.** Strength is how much a change here helps
the next change: how many callers pay the cost, how often the area changes (the
hot spots from step 1), and how confident the count is. That order is the report
order.

**A named target gets its own section, not a rank position.** Ranking is global,
and global ranking always buries the specific: a rule duplicated across five
callers outranks a defect confined to one method every time, so when the user
named a file, class, or diff, its own findings sink below the cut and they read a
report that never mentions the thing they asked about. So split the report when
the invocation named a target — that target's findings first, in their own
section, ranked only among themselves, and reported even when they are weak.
"These counts fired here, these did not" is a real answer to the question that was
asked. The system-wide ranking follows underneath. Label which section a candidate
is in, and never merge the two.

### 3. Present candidates as an HTML report

Write the report into the project's temporary directory, so it stays findable
weeks later. Take `<tmp>` as the project's temporary directory — `./tmp` unless the
project declares another; load, through the Skill tool, the skill that resolves
the kit's working files, which also makes it ready to write — and write to
`<tmp>/architecture-review-<area>-<YYYY-MM-DD>.html`, where `<area>` is a short
slug for what was scanned (`tmp/architecture-review-themes-2026-08-23.html`).
Same-day reruns over the same area overwrite; a different area gets its own file.

`<tmp>` is kept out of git, so the report survives the session without
landing in the repo. Never write the report to `$TMPDIR` or any other ad hoc
temporary path in place of that location — a hashed temp path is unrecoverable the moment the terminal scrollback
is gone, which is the same as not writing it.

Open it for the user — `xdg-open <path>` on Linux, `open <path>` on macOS,
`start <path>` on Windows — and tell them the path relative to the repo root.

**Candidates appear in rank order, strongest first**, each carrying its
`Strong` / `Worth exploring` / `Speculative` badge, so the page reads as a
ranking from top to bottom rather than a list to be searched.

The report is **self-contained** — inline styling, hand-built diagrams, no
external script or stylesheet; [HTML-REPORT.md](HTML-REPORT.md) says why. Each
candidate gets a **before/after visualisation**. Be visual.

For each candidate, render a card with:

- **Files** — which files and classes are involved, with `file:line`
- **Count** — which count from §2 fired, and its number ("arity of 6"; "three
  class methods threading `page`"; "a hash with four literal keys")
- **Cost** — §2's closer: the caller it burdens, or the change it makes harder.
  Mandatory
- **Reach** — §2's walk: the entry points that get to it, or what was searched
  when it found none. Mandatory
- **Solution** — one sentence on what would change, in the shape it would take:
  fold onto the model, reuse the existing derivation, name the structure
- **Before / After diagram** — side-by-side, custom-drawn
- **Recommendation strength** — the badge, matching its rank position

Where a candidate proposes a **new class**, add one monospaced line: the
`initialize` it would take. Nothing more — no method list, no implementation.
Candidates described in prose all read as reasonable, and two whose
constructors would be identical are one candidate; the line is what makes the
difference visible. If it cannot be written — if what the class takes is "the
record, and it'll pull what it needs" — that is the finding: this is a method on
whatever owns the record, and the card says that instead.

End the report with a **Top recommendation** section: the first-ranked
candidate, one sentence on why it leads, and an anchor to its card.

**Use GLOSSARY.md vocabulary for the domain, and the codebase-design skill's
vocabulary for the shape.** If `GLOSSARY.md` defines "Order," talk about the
`Order` model and the `Order::Intake` domain object — not "the FooBarHandler,"
and not "the Order intake module."

**ADR conflicts**: if a candidate contradicts an existing ADR, only surface it
when the friction is real enough to warrant revisiting the ADR. Mark it clearly
in the card (e.g. a warning callout: _"contradicts ADR-0007 — but worth
reopening because…"_). Don't list every theoretical refactor an ADR forbids.

See [HTML-REPORT.md](HTML-REPORT.md) for the full HTML scaffold, diagram
patterns, and styling guidance.

### 4. Stop, and offer

Report the path and the ranking in two or three lines. Then stop. The run is
complete, and the user may well be done — a survey they read and act on next
month is the normal outcome.

Offer this for a `Worth exploring` or `Speculative` candidate, and act only if
the user picks it. §5 takes the `Strong` band:

- **Explore a candidate?** Load, through the Skill tool, the skill that pressure-tests a direction, and
  run it on the candidate with the person: state what it commits
  to — what state the object holds, what moves onto the model, which callers
  change — and get agreement. Then load, through the Skill tool, the skill that drafts a lean
  ticket and, if installed, the skill that adds the kit's fields to a filed
  ticket, draft it with them, and file it only on approval. Name the filed
  ticket and say it can be built by its number — building a ticket designs one
  that has no plan first. Don't walk into design from here on your own.

It is an offer rather than a step: a candidate below the top band moves only
when the user asks.

Two side effects are worth doing inline if the conversation continues:

- **A candidate names a concept not in `GLOSSARY.md`?** Capture the term — load, through the Skill tool, the skill that
  keeps the project's glossary and ADRs, which says whether that is a write or
  a record. A record goes
  in the report, and, if §5 files that candidate, verbatim into the child
  ticket's acceptance criteria as a process step: the change writes the
  recorded term into the project's `GLOSSARY.md` as recorded. The report lives
  in gitignored `<tmp>` and the ticket does not.
- **User rejects a candidate with a load-bearing reason?** Offer an ADR, framed
  as: _"Want me to record this as an ADR so future architecture reviews don't
  re-suggest it?"_ Only offer when the reason would actually be needed by a
  future explorer to avoid re-suggesting the same thing — skip ephemeral reasons
  ("not worth it right now") and self-evident ones.

Both formats — a glossary entry's and an ADR's — belong to the skill that keeps
the project's glossary and ADRs. Load it through the Skill tool rather than
inventing a shape here.

<!-- FORK: everything below this marker is local. Keep it when porting upstream changes. -->

### 5. File the `Strong` band

Turn the top band into work the kit can build by number. This is the only
part of a run that writes outside `<tmp>`.

**The badge is the gate.** §1 tells you to cast wide and calls two candidates
under-searched — right for a survey, and the reason every card must not become a
ticket. `Strong` converts; the rest stays on the page for §4.

**Name what you are about to file, and take a no.** List the epic and the child
titles before creating anything, for the user to settle with the list — the way
the skill that adds the kit's fields to a filed ticket settles a set's, if it is
installed; load it through the Skill tool. Installed or not, the scan applies
its own `epic` and `improve-codebase` labels below. A
declined filing leaves the report, which is the run succeeding.

**Check the open `improve-codebase` issues first.** A rerun over the same area
re-derives the same counts, so a candidate one of them already names is reported
as filed rather than opened again.

#### The epic

One issue per run, in the form every epic the kit files takes — load, through
the Skill tool, the skill that owns an epic's form. The idea it states names the area and
the date, and its children are listed in rank order, strongest first. It is the
set's one epic: whatever else this run loads files no second.

**Its body carries a `**Scan scope:**` line**, giving the direction as the user
named it, or `unscoped` when §1 inferred the area.

Store the ranking on it — load, through the Skill tool, the skill that stores and finds a ticket's
artifacts — kind `ranking`. Cite the
HTML report's path beside it as a local convenience: `<tmp>` is gitignored, so
the path is dead from a fresh clone and the comment is what survives.

#### The children

One per surviving candidate, in rank order, each carrying:

- **The `improve-codebase` label.** This scan is the only thing that applies it,
  because the label records where the finding came from, and only a ticket
  from here carries the counts the scan observed.
- **The card's Cost as the problem, its Solution as the intended shape**, and
  the constructor line where the card had one — both under a sentence saying
  only the acceptance criteria bind, and that the shape is what the scan
  proposed rather than what the ticket requires. The ticket format requires
  that sentence of any ticket carrying implementation detail, and this one
  always does. Without it the shape arrives wearing an authority a read-only
  scan cannot confer, and gets built.
- **The Cost, the Reach, and the counts that fired, stated in the body as what
  the scan observed.** Each count goes by the codebase-design skill's name for
  it, with what it fired on and its number — "arity of 6" on the constructor it
  counted, "three class methods threading `page`" — so whoever reviews the PR
  can check the change against it without rerunning the scan. This is the one
  place on the ticket that holds the counts, and none of it binds. The scan
  reads; it runs nothing. A miscounted
  caller or a cascade it did not know was declared reaches the ticket
  indistinguishable from a fact, and every reader downstream inherits it — the
  ticket's own premise is the thing least likely to be rechecked. The reach
  travels for the same reason it goes on the card: an implementer redoing the
  walk is paying the cost §2 exists to spare the reader. An undetermined reach
  crosses over too, with what was searched — that is a lead, not a blank.
- **Acceptance criteria an unattended build can pass without a ruling**, and
  only those: a guarded keep — every consumer of the code the child changes
  still gets what it got before, and the existing tests on that code keep every
  assertion they had, naming the consumers where the Reach names them — and
  process steps: before designing, re-count what the scan observed and amend
  the issue; and, where §3 recorded a glossary term for the candidate, write
  it into `GLOSSARY.md`. A count is not one of them. It is a property of the code's layout,
  which the skill that drafts a lean ticket treats as a route, so as a
  criterion it would stop an unattended build for a ruling only a person can
  make.
- **Out of scope**, naming the neighbouring cards this ticket leaves alone.
  Someone implementing off a ranked list will otherwise take the next one down.

A child is filed *specified*, not *settled*: its plan is added when the ticket
is built.

#### Close on the filed tickets

Whatever a loaded skill offers once the set is filed, this run launches no
agent on the children; it closes as below.

Filed, a child is ready to build: building a ticket by its number designs one
that has no plan first, so this run designs none. The child's criteria hold
whatever builds it to what its consumers get today, and its body carries the
counts that fired for whoever reviews the change to check it against.

**Then report, and stop:** the epic and each child filed, with its issue
number, in rank order, strongest first, and any candidate reported as already
filed rather than opened again — and say that each child can be built by its
number, one ticket at a time.

## Never

- Make implementation changes. This is a scan, a report, and the tickets in §5.
- Start or design a child. §5 files them and names them, then stops; starting
  is building a ticket by its number, one ticket at a time.
- Design a candidate in the report. One constructor line is the ceiling.
- File a child whose problem statement asserts the scan's findings as verified.
- Ship a card missing its Cost or its Reach.
- Discard a candidate because its reach could not be determined. §2 says why.
- Score a class down for anything on the not-a-finding list.
- Propose relocating a file as the finding. Ownership first, layout after.
- Write the report anywhere but the project's `<tmp>` directory.

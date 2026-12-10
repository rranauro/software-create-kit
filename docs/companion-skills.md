# Companion skills

I found [Matt Pocock's suite][pocock] about seven months after building this, and
took the nuggets that fit. Four of his skills now live in the plugin as forks,
and one of his ideas was replaced outright.

| Forked as | From | What it supplies | What the fork changes |
|---|---|---|---|
| `hygiene:improve-codebase-architecture` | `improve-codebase-architecture` | The scan `/plan:architect` offers when the topic is "this area feels wrong" rather than a specific question, and the one thing that files an `improve-codebase` ticket. | Upstream's module/depth/seam vocabulary becomes the project's codebase-design skill's; "name the caller it costs" is a gate, paired with the candidate's reach, stated but never weighted; the report goes to the project's tmp directory, not `$TMPDIR`; its `Strong` band is filed as tickets under an epic, named in rank order. |
| `plan:grilling` | `grilling` | The confirmation pass over a converged direction or a ticket's boundary. | Fenced to what the change builds; asserts with evidence rather than interrogates; asks only where the choice changes performance, testability or maintainability, with one alternative; raises no edge case without its input and path. |
| `plan:to-tickets` | `to-tickets` | Cutting an epic into dependency-ordered tracer-bullet tickets. | Files on the tracker the project's instructions declare, or gives the set as text; writes criteria by the ticket format; adds an out-of-scope section; applies no label; reads a workflow's additions before the breakdown; model-invocable, so a conversation can hand a set to it. |
| `plan:domain-modeling` | `domain-modeling` | Writing the glossary and the ADRs, at the points where the model actually changes — a term argued in `/plan:architect`, a concept or an alternative the designer marks a candidate for a person to write, the two artifacts a `hygiene:improve-codebase-architecture` scan leaves behind, or a person asking for it. | Says where it is reached from; an ADR must not restate a mechanism a doc already owns; an entry is written only on a branch that carries it to review, and recorded into the caller's plan or ticket anywhere else. |

`grill-with-docs` is deliberately not forked: upstream it is a one-line composer
that calls `grilling` and `domain-modeling` back to back, and both halves are
here under their own names. The designer already runs the grill and
`/plan:architect` offers it; reach for `plan:domain-modeling` alongside it when the model itself is what
the conversation is changing.

The table's last column is what each fork deliberately changes; its own
`SKILL.md` is what it now says, and its `UPSTREAM` sidecar the upstream commit
it was forked from. The commands name the forks
explicitly, so a command never reaches the upstream copy — but the model
picking a skill on its own sees both descriptions, and two near-twins make the
fork stop reliably winning. The portable plugins are the exception: `plan`
installs without `build`, so its skills reach each companion by
what it does rather than by name (ADR 0015), and find whichever copy the session
has. The `rails:` skills
install without `build` too, and name only each other, which ADR 0015 allows;
`pr-upkeep`'s skills install without it and name nothing outside themselves.

## Design skills a project configures

The kit names no design skill. Where a command, skill or agent needs a
placement, codebase-design or load-bearing-tests judgment, it asks
`core:design-skills`, which reads the project's `## Design skills` section; a
role the project leaves out is the reader's own judgment, said so where it
reports. The skill owns the roles and the format.

A Rails project installs the `rails` plugin — `build` does not install it — and
names its skills for the three roles in `CLAUDE.md`:

```markdown
## Design skills
- placement: `rails:behavior-placement`
- codebase design: `rails:rails-codebase-design`
- load-bearing tests: `rails:rails-load-bearing-specs`
```

A project in another language names its own skills, or agents, for the roles
it has them for, and leaves the rest out.

## Every piece names its author

A skill, command or agent gets copied into another project on its own, and the
repo-root `LICENSE` does not go with it. So each one carries a `license:` line
in its frontmatter — the one place a skill directory, a single-file command and
a single-file agent all have, and one the model is never handed as
instructions. A piece written here carries exactly:

```yaml
license: MIT — Copyright (c) 2026 Ron Ranauro, https://github.com/rranauro/software-create-kit
```

One line rather than the MIT text: it names the terms, the holder and where the
full text lives, and the permission paragraph in a command or agent body would
be prompt text read on every run. A vendored skill's line differs, and
[Vendoring](#vendoring) says how.

`scripts/lint.sh` fails a skill, command or agent that lacks it, so a new piece
cannot ship anonymous.

## Vendoring

A skill directory is **vendored** when it contains text taken from somewhere
else. Copying one in looks like an ordinary file copy and passes every other
check, so what it must carry is stated here, not left to be inferred from an
existing fork.

**It records where it came from, in one of two ways:**

- **An `UPSTREAM` sidecar**, for a fork that tracks its upstream.
  `scripts/adopt-skill.sh` writes it from whichever checkout `SKILLS_REPO`
  names, and `scripts/check-upstream.sh` reads it, so drift is a command away.
- **A `metadata.credits` block in `SKILL.md` frontmatter**, for a derivation
  that does not track its upstream — copied by hand, adapted heavily, or
  combined from more than one source. Each entry names the skill, the author and
  a url pinned to a sha, so the point it was taken at is recoverable even though
  no script diffs it:

  ```yaml
  metadata:
    credits:
      - skill: pr
        author: Matt Pocock
        url: "https://github.com/mattpocock/skills/blob/a7d038f/skills/engineering/pr/SKILL.md"
  ```

**It carries each upstream's notice.** The licences worth vendoring under all
require their notice to travel with the copy. The first upstream's goes in
`LICENSE`; each further upstream's goes in `LICENSE-<owner>` beside it. A
derivation of a derivation carries both: a skill that reproduces one author's
text by way of another's fork of it carries the original's notice as well as
the fork's.

**The carried terms govern that directory's upstream text, and nothing else.**
They do not cover the rest of the plugin, which is under the `LICENSE` at the
repo root, and they do not make the local changes inside the directory the
upstream author's. Those are ours, under the root licence, alongside the
upstream text they sit with.

**So the kit's claim never goes in a notice file.** A `LICENSE` or
`LICENSE-<owner>` in a skill directory still means upstream text, and only
that. What the kit wrote is claimed in the skill's `license:` line, which names
every ancestor's copyright first, each with the notice file that carries it, and
then the kit's changes:

```yaml
license: MIT — Copyright (c) 2026 Matt Pocock (LICENSE), Copyright (c) <year> <owner> (LICENSE-<owner>); changes Copyright (c) 2026 Ron Ranauro, https://github.com/rranauro/software-create-kit
```

A skill carried unchanged names its ancestors and stops there, because none of
its text is the kit's.

**Re-adopting a fork wipes its line**, since `adopt-skill.sh` replaces the whole
directory from upstream. The lint then fails until whoever re-adopted writes it
back — deciding, as they do, whether any of the kit's changes survived. Porting
upstream changes by hand never touches the line.

**It has a row in the table below**, naming the directory, its upstream, and
which of the two records it.

**`scripts/lint.sh` holds a declared fork to its notices, its `license:` line
and the row below.** The line must read exactly as the notice files dictate —
each one's own `Copyright` line, in order, with the file named after it — and a
credited skill carries one notice per `credits` entry, so a dropped ancestor or a
wrong holder fails as surely as a dropped `LICENSE`.
Whether a fork still differs from upstream is a judgment no script makes. A
copy that declares nothing cannot be caught that way; the declaration is the
part a person adding a fork owes.

### What is vendored

| Directory | Upstream | Recorded by |
|---|---|---|
| `domain-modeling` | mattpocock/skills `domain-modeling` | `UPSTREAM` |
| `grilling` | mattpocock/skills `grilling` | `UPSTREAM` |
| `improve-codebase-architecture` | mattpocock/skills `improve-codebase-architecture` | `UPSTREAM` |
| `reviewer` | mattpocock/skills `pr` | `metadata.credits` |
| `to-tickets` | mattpocock/skills `to-tickets` | `UPSTREAM` |

`domain-modeling`, `grilling` and `to-tickets` are under
`plugins/plan/skills/`, `improve-codebase-architecture` under
`plugins/hygiene/skills/`, and `reviewer` under `plugins/review/skills/`.

## Why the architecture scan is forked and not called

The upstream scan is built on the vocabulary of its `codebase-design` sibling —
module, interface, depth, seam, adapter — and looks for shallow modules,
extracted-for-testability functions, and leakage across seams. Against a Rails
codebase that combination reliably produces findings this project's conventions
positively require: inject the database, move behavior off the model so it tests
without one, treat a concern or a callback as a smell. There was also no way for
it to conclude a class was already fine.

The fork keeps everything that made it good — the hot-spot scoping, the visual
before/after report, the ADR and `GLOSSARY.md` side effects — and changes four
things:

- **The axis.** The codebase-design skill the project configures replaces
  `codebase-design` — for a Rails project, `rails:rails-codebase-design`: counts
  that either fire or don't, and an explicit list of what is *not* a finding,
  which is what stops the false positives above at the door.
- **The gate.** *Name the caller it costs, or the change it makes harder* is a
  discard condition, not a nice-to-have. A count is a lead; only the cost makes
  it a candidate.
- **Where the report lands.** The project's temporary directory, `./tmp` unless
  it declares another, ranked strongest to weakest — not a hashed `$TMPDIR` path that is unrecoverable the
  moment the scrollback is gone.
- **Where it stops.** At the report. Upstream walks straight from a picked
  candidate into a design conversation; here a picked candidate is filed as a
  ticket on approval, and its design is added when the ticket is built by its
  number, re-grounded in the code then. The survey has to be worth running for its own sake, because most runs
  end with someone reading it and getting on with something else.

`codebase-design` itself is not forked — a Rails project configures
`rails:rails-codebase-design`, written here rather than adopted, for the same
reasons.

The two suites compose rather than compete. The codebase-design skill asks
what shape an object should take; the placement skill asks *whose* the
behavior is; `plan:domain-modeling` asks what the thing is *called* and
whether the glossary already answers that. And go read the rest of his suite regardless of whether you use this one.

[pocock]: https://github.com/mattpocock/skills

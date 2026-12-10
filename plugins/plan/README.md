# plan

The planning phase: think a technical topic through with a person,
pressure-test the direction, settle the project's terms and decisions, and end
in lean tickets only if the conversation earns them, otherwise in a written
summary. It needs no GitHub workflow, and uses the project's own skills for
terms, tickets and design where it has them.

## Install

```
/plugin install plan@software-create-kit
```

`build` and `hygiene` install it as a dependency. It needs nothing else. For an
agent other than Claude Code, the [`skills`](https://github.com/vercel-labs/skills)
CLI installs it:

```
npx skills add rranauro/software-create-kit --skill architect --skill grilling --skill asking-a-human --skill domain-modeling --skill writing-tickets --skill to-tickets
```

## Commands you type

- `/plan:architect` — talk a problem through; it files lean tickets only if the conversation earns them.
- Ask Claude to grill a plan or a ticket's boundary.
- Ask Claude to write a ticket, or to cut a piece of work into tickets.
- Ask Claude to add a term to the glossary or record a decision as an ADR.

## What it reads in `CLAUDE.md`

- `## Tickets` — the tracker to file on; with none named, tickets come back as text and nothing is filed.
- Where the glossary and ADRs live — a `glossary:` or `adr:` line, or a sentence saying so; else `GLOSSARY.md` and `docs/adr/`.

It reads `AGENTS.md` as well as `CLAUDE.md`. A project with `plan` installed
without `core` has no setup command to propose these, so it names its tracker
by hand, in either file:

```markdown
## Tickets
tickets: GitHub issues on <owner>/<repo>
```

## Why it works this way

**Better designs, not faster typing.** `/plan:architect` and the build plugin's
designer are the foundation — an argument with the model about the problem, and
then a grilling of the shape of the answer, before any code exists. What comes
out is a design that's easier to debug and needs less hand-holding, which is
what makes it reasonable to hand the coding to the model.

They're deliberately separate. A conversation that has somewhere to be stops
being a conversation: if every session ends in tickets, the model starts
narrowing options in turn two so a decision can be reached. `/plan:architect` is
allowed to end unresolved. The designer is where rigor is unconditional, and it
runs only once there is a ticket saying what is being built. It runs with no
person to argue with, so the argument about the shape of the answer is a
grilling pass it runs on its own choice; a person who wants to argue it grills
the stored plan with `plan:grilling`.

**Tickets should state the problem, not the solution.** `plan:writing-tickets`
pushes the outcome into vocabulary the app already has — not "output
`data-field` names are a superset of the input's," which sends someone off to
write a parser, but "the redesigned component must still declare every field the
original declared," which sends them to the schema.

## Vendored skills

Three of this plugin's skills are forks of
[Matt Pocock's suite](https://github.com/mattpocock/skills), recorded as
[Vendoring](#vendoring) requires.

| Directory | Upstream | Recorded by |
|---|---|---|
| `domain-modeling` | mattpocock/skills `domain-modeling` | `UPSTREAM` |
| `grilling` | mattpocock/skills `grilling` | `UPSTREAM` |
| `to-tickets` | mattpocock/skills `to-tickets` | `UPSTREAM` |

| Forked as | From | What it supplies | What the fork changes |
|---|---|---|---|
| `plan:grilling` | `grilling` | The confirmation pass over a converged direction or a ticket's boundary. | Fenced to what the change builds; asserts with evidence rather than interrogates; asks only where the choice changes performance, testability or maintainability, with one alternative; raises no edge case without its input and path. |
| `plan:to-tickets` | `to-tickets` | Cutting an epic into dependency-ordered tracer-bullet tickets. | Files on the tracker the project's instructions declare, or gives the set as text; writes criteria by the ticket format; adds an out-of-scope section; applies no label; reads a workflow's additions before the breakdown; model-invocable, so a conversation can hand a set to it. |
| `plan:domain-modeling` | `domain-modeling` | Writing the glossary and the ADRs, at the points where the model actually changes — a term argued in `/plan:architect`, a concept or an alternative the designer marks a candidate for a person to write, the two artifacts the hygiene plugin's architecture scan leaves behind, or a person asking for it. | Says where it is reached from; an ADR must not restate a mechanism a doc already owns; an entry is written only on a branch that carries it to review, and recorded into the caller's plan or ticket anywhere else. |

`grill-with-docs` is deliberately not forked: upstream it is a one-line composer
that calls `grilling` and `domain-modeling` back to back, and both halves are
here under their own names. The designer already runs the grill and
`/plan:architect` offers it; reach for `plan:domain-modeling` alongside it when
the model itself is what the conversation is changing.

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

**It has a row in its plugin's README**, under that README's `## Vendored
skills`, naming the directory, its upstream, and which of the two records it.
A fork's row in the table of changes beside it is what the fork deliberately
changes; its own `SKILL.md` is what it now says, and its `UPSTREAM` sidecar the
upstream commit it was forked from.

**`scripts/lint.sh` holds a declared fork to its notices, its `license:` line
and that row.** The line must read exactly as the notice files dictate — each
one's own `Copyright` line, in order, with the file named after it — and a
credited skill carries one notice per `credits` entry, so a dropped ancestor or
a wrong holder fails as surely as a dropped `LICENSE`. Whether a fork still
differs from upstream is a judgment no script makes. A copy that declares
nothing cannot be caught that way; the declaration is the part a person adding a
fork owes.

**A fork must win over its upstream.** The commands name the forks explicitly,
so a command never reaches the upstream copy — but the model picking a skill on
its own sees both descriptions, and two near-twins make the fork stop reliably
winning. The portable plugins are the exception: `plan` installs without
`build`, so its skills reach each companion by what it does rather than by name
([ADR 0015](../../docs/adr/0015-a-portable-skill-reaches-its-companions-by-what-they-do.md)),
and find whichever copy the session has. The `rails` skills install without
`build` too, and name only each other, which ADR 0015 allows; `pr-upkeep`'s
skills install without it and name nothing outside themselves.

## Licence

MIT — see [LICENSE](../../LICENSE). The vendored skills above carry their
upstream's notice too, as [Vendoring](#vendoring) describes.

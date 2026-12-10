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

## Licence

MIT — see [LICENSE](../../LICENSE).

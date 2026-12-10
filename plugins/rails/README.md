# rails

Four axes for judging Rails code: where behavior belongs, what shape an object
should take, whether one RSpec example is load-bearing, and whether a
load-bearing one may be left out of the default suite run. The kit consults
them only where a project names them.

## Install

```
/plugin install rails@software-create-kit
```

Nothing installs it for you, and it needs nothing else. For an agent other than
Claude Code, the [`skills`](https://github.com/vercel-labs/skills) CLI installs
it:

```
npx skills add rranauro/software-create-kit --skill rails-codebase-design --skill behavior-placement --skill rails-load-bearing-specs --skill rails-excludable-specs
```

## Commands you type

None: name the skills in the project's `CLAUDE.md`, and the kit consults them.

## What it reads in `CLAUDE.md`

Nothing. The project's `## Design skills` names it, as
[companion skills](../../docs/companion-skills.md#design-skills-a-project-configures)
shows.

## Licence

MIT — see [LICENSE](../../LICENSE).

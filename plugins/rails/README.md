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
[Design skills a project configures](#design-skills-a-project-configures)
shows.

## Design skills a project configures

The kit names no design skill. Where a command, skill or agent needs a
placement, codebase-design or load-bearing-tests judgment, it asks the `core`
plugin's `design-skills` skill, which reads the project's `## Design skills`
section; a role the project leaves out is the reader's own judgment, said so
where it reports. That skill owns the roles and the format.

A Rails project installs this plugin — `build` does not install it — and
names its skills for the three roles in `CLAUDE.md`:

```markdown
## Design skills
- placement: `rails:behavior-placement`
- codebase design: `rails:rails-codebase-design`
- load-bearing tests: `rails:rails-load-bearing-specs`
```

A project in another language names its own skills, or agents, for the roles
it has them for, and leaves the rest out.

## Why it works this way

**Behavior decisions belong with the human, not the model.** Model, domain
object, or service is a structural call you live with, so
`rails:behavior-placement` hands you the priority order and the smells that
mean you got it wrong — the loudest being a `Service.call(model:, …)` whose
body mostly reads from `model`.

## Licence

MIT — see [LICENSE](../../LICENSE), and the plan plugin's
[Every piece names its author](../plan/README.md#every-piece-names-its-author).

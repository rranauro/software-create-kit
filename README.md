# software-create-kit

A [Claude Code](https://claude.com/claude-code) plugin marketplace for solo developers on serious
projects through to teams of developers. Its skills are written to the
[Agent Skills](https://agentskills.io) open standard, and the kit has been used
with Claude Code on significant projects. Add it, install the
plugins you want, and ask Claude what they do.[^1]

## What this solves

Orchestrating AI coding agents on a significant software project takes
structured planning and review, not just capable models. Once a person plans
with the agent and the agent then builds and reviews large features unattended,
the bottleneck moves from writing code to reviewing it. `software-create-kit` provides for unattended implementation and code reviews, alerting the human in the loop when competing implementations require human judgement or when satisfying acceptance criteria can only be evaluated by human judgement. This allows 
agents to do what they do best and leaves developers what only they can give: the
architecture decision making, and the human judgement modern software requires.

The kit borrows ideas from
[mattpocock/skills](https://github.com/mattpocock/skills): especially grilling a
direction before committing to it, domain modeling (a glossary and Architectural
Decision Records "ADRs"), and cutting a big idea into smaller tickets with blocking edges that processes tickets in the correct order. Another important idea borrowed from [matt](https://www.mattpocock.com/) is the idea of agentic, periodic review and remediation of the code base. See [hygiene](plugins/hygiene/).

The kit was built for any technology stack and it is modular: the pieces that
assume a specific stack, ie., Ruby on Rails or RSpec are few, and a project chooses or replaces them. For
example, the [`rails`](plugins/rails/) plugin reminds the agent how to do things
the "rails way".

A TypeScript or React project leaves `rails` uninstalled, names its own skills
and roles.

## Plugins

| Plugin | What it does | Install | Depends on |
|---|---|---|---|
| [plan](plugins/plan/) | Think a topic through with a person, pressure-test it, settle its terms, and end in lean tickets or a written summary | `plan@software-create-kit` | — |
| [build](plugins/build/) | Take one GitHub ticket, by its number, to an open PR in its own worktree; walk the branch in the running app; reclaim the worktree | `build@software-create-kit` | plan, core, review |
| [review](plugins/review/) | Two independent votes on whether a person must look at a pull request before it is approved | `review@software-create-kit` | core |
| [core](plugins/core/) | Read what a project says about how the kit runs there: its rules, gates, working files, design skills and ticket records | `core@software-create-kit` | — |
| [land](plugins/land/) | Land your own PR: answer its review comments, merge its base in on a conflict (`/land:resolve-conflict <pr>`), arm auto-merge | `land@software-create-kit` | — |
| [hygiene](plugins/hygiene/) | Periodic upkeep: rank an area's misshapen objects, prune the spec suite, and file what it finds as tickets | `hygiene@software-create-kit` | core, plan |
| [rails](plugins/rails/) | The Rails design axes: where behavior belongs, object shape, and whether an RSpec example is load-bearing or excludable | `rails@software-create-kit` | — |

## Getting started

The kit needs **GitHub** (via `gh`) and **git worktrees**. Install it from
GitHub, not from a local clone, on one of two lines:

- **A release (recommended).** Pick a tag from
  [Releases](https://github.com/rranauro/software-create-kit/releases), the
  newest unless you have a reason to pick another. The install stays on it
  until you move it.
- **Latest.** Leave off `#<release>`, and the install follows `main` and
  receives every merge, a rewritten skill included.

```
/plugin marketplace add rranauro/software-create-kit#<release>
/plugin install <plugin>@software-create-kit
```

Each plugin's dependencies come with it. After installing, updating or moving
a plugin, run `/reload-plugins` to load it into a running session; a new
session loads it anyway.

## Set up a project

Every setting has a default, so a project can start with none. The steps below
are the minimum worth doing first. Each plugin's README lists every section it
reads:
[plan](plugins/plan/README.md#what-it-reads-in-claudemd) ·
[build](plugins/build/README.md#what-it-reads-in-claudemd) ·
[review](plugins/review/README.md#what-it-reads-in-claudemd) ·
[core](plugins/core/README.md#what-it-reads-in-claudemd) ·
[land](plugins/land/README.md#what-it-reads-in-claudemd) ·
[hygiene](plugins/hygiene/README.md#what-it-reads-in-claudemd) ·
[rails](plugins/rails/README.md#what-it-reads-in-claudemd).

`core`, `review` and `land` run on their defaults. `plan` does too, but
with no tracker named it hands tickets back as text; its README says how to
name one. `build` and `hygiene` file tickets and apply labels, so they want step 1;
`build` also wants step 2.

1. **Run `/core:setup`** (install `core` alone if no other plugin brought it).
   It reads what the project already states — its tracker, its test, lint and
   security commands, its glossary and ADRs, the design skills the session has
   — and prints a block to paste into `CLAUDE.md` or `AGENTS.md`, and the
   `gh label create` commands for the kit labels the repo lacks.
2. **Run `/build:setup-worktrees`.** It reads how the project makes a worktree
   and runs its app, and prints a `## Worktrees` section to paste the same way.
   [Worktrees](docs/worktrees.md) walks through it.

Neither writes or creates anything.

## Updating

**On a release**, updating finds nothing newer, so auto-update is safe to leave
on. To move to a newer release, read its notes on
[Releases](https://github.com/rranauro/software-create-kit/releases), which say
what changed since the one before, then
remove the marketplace and add it again at the new tag. Removing a marketplace
uninstalls every plugin installed from it, so note which ones you had, and
install them again at the scope each was in:

```
/plugin marketplace remove software-create-kit
/plugin marketplace add rranauro/software-create-kit#<new-release>
/plugin install <plugin>@software-create-kit
```

**On latest**, turn on auto-update: run `/plugin`, open **Marketplaces**,
select `software-create-kit`, and enable it. Third-party marketplaces start
with it off. To update by hand, choose **Update marketplace** there instead,
which updates every plugin you installed from it, or run
`claude plugin update <plugin>@software-create-kit` for one plugin.

**Switching lines** is the same remove, add and reinstall: add the
marketplace with `#<release>` to move to a release, or without it to follow
latest.

## License

MIT — see [LICENSE](LICENSE).

The lead-session subagents in `.claude/agents/` (`research`, `builder`,
`reviewer`) come from Brad Bonanno's *Give Fable a team* guide and are used with
his permission: [youtube.com/@bradbonanno](https://youtube.com/@bradbonanno).
The MIT licence above does not extend to them.

[^1]: `claude-kit` is this marketplace's predecessor. If you installed it,
    remove it before installing software-create-kit.

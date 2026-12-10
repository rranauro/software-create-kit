# software-create-kit

A [Claude Code](https://claude.com/claude-code) plugin marketplace for solo developers on serious
projects through to teams of developers. Its skills are written to the
[Agent Skills](https://agentskills.io) open standard, and the kit has been used
with Claude Code on very large Ruby on Rails projects. Add it, install the
plugins you want, and ask Claude what they do.[^1]

## What this solves

Orchestrating AI coding agents on a significant software project takes
structured planning and review, not just capable models. Once a person plans
with the agent and the agent then builds and reviews large features unattended,
the bottleneck moves from writing code to judging it. software-create-kit lets
agents do what they do best and leaves developers what only they can give: the
architecture, and the human judgement modern software requires.

The kit borrows ideas from
[mattpocock/skills](https://github.com/mattpocock/skills): especially grilling a
direction before committing to it, domain modeling (a glossary and Architectural
Decision Records "ADRs"), and cutting a plan into tickets.

The kit was built on Ruby on Rails projects, and it is modular: the pieces that
assume Rails or RSpec are few, and a project chooses or replaces them. For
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
| [pr-upkeep](plugins/pr-upkeep/) | Keep your own PR moving: answer its review comments, resolve a merge conflict, arm auto-merge | `pr-upkeep@software-create-kit` | — |
| [hygiene](plugins/hygiene/) | Periodic upkeep: rank an area's misshapen objects, prune the spec suite, and file what it finds as tickets | `hygiene@software-create-kit` | core, plan |
| [rails](plugins/rails/) | The Rails design axes: where behavior belongs, object shape, and whether an RSpec example is load-bearing or excludable | `rails@software-create-kit` | — |

## Getting started

```
/plugin marketplace add rranauro/software-create-kit#<release>
/plugin install <plugin>@software-create-kit
```

Install from GitHub, not from a local clone, on one of two lines:

- **A release (recommended).** Put a tag from
  [Releases](https://github.com/rranauro/software-create-kit/releases) in place
  of `<release>`: the newest one, unless you have a reason to pick another. The
  install stays on that release until you move it to a newer one.
- **Latest.** Add the marketplace without a ref, and the install follows `main`
  and receives every merge, a rewritten skill included:

  ```
  /plugin marketplace add rranauro/software-create-kit
  ```

Each plugin's dependencies come with it. The kit needs **GitHub** (via `gh`) and **git
worktrees**.

## Set up a project

Every setting has a default, so a project can start with none. This is the
minimum worth doing first; each plugin's README lists the rest under
**What it reads in `CLAUDE.md`**.

### Plugins that need no setup

`core`, `review` and `pr-upkeep` run on their defaults. `plan` does too, but
with no tracker named it hands tickets back as text instead of filing them;
[its README](plugins/plan/README.md#what-it-reads-in-claudemd) says how to name
one.
`build` and `hygiene` file tickets and apply labels, so they want what
`/core:setup` prints.

### Run `/core:setup`

Run `/core:setup` in the project. `core` comes with `build`, `review` and
`hygiene`, or install it alone. It reads what the project already states — its
tracker, its test, lint and security commands, its glossary and ADRs, the
design skills the session has — and prints a block to paste into `CLAUDE.md` or
`AGENTS.md`, and the `gh label create` commands for the kit labels the repo
lacks. It writes nothing and creates nothing. Then set up worktrees, [below](#worktrees).

### Worktrees

Run `/build:setup-worktrees` in the project. It reads how the project makes a
worktree and runs its app, and prints a `## Worktrees` section to paste into
`CLAUDE.md` or `AGENTS.md`; it writes nothing. [Worktrees](docs/worktrees.md)
walks through it.

### Everything else

Each plugin's README lists every section it reads:
[plan](plugins/plan/README.md#what-it-reads-in-claudemd) ·
[build](plugins/build/README.md#what-it-reads-in-claudemd) ·
[review](plugins/review/README.md#what-it-reads-in-claudemd) ·
[core](plugins/core/README.md#what-it-reads-in-claudemd) ·
[pr-upkeep](plugins/pr-upkeep/README.md#what-it-reads-in-claudemd) ·
[hygiene](plugins/hygiene/README.md#what-it-reads-in-claudemd) ·
[rails](plugins/rails/README.md#what-it-reads-in-claudemd).

## Updating

However a plugin changed — installed, updated or moved — run `/reload-plugins`
to load it into a running session; a new session loads it anyway.

### On a release

Updating a release install, by hand or automatically, finds nothing newer, so
auto-update is safe to leave on. Each release's notes on
[Releases](https://github.com/rranauro/software-create-kit/releases) say what
changed since the one before.

To move to a newer release, read its notes, then remove the marketplace, add it
again at the new tag, and install your plugins again, each at the scope you had
it in. Removing a marketplace uninstalls every plugin installed from it, so note
which ones you had first:

```
/plugin marketplace remove software-create-kit
/plugin marketplace add rranauro/software-create-kit#<new-release>
/plugin install <plugin>@software-create-kit
```

The same steps, without a ref, move a release install to the latest line.

### On latest

Claude Code's own update controls apply:

- **Automatically.** Run `/plugin`, open **Marketplaces**, select
  `software-create-kit`, and enable auto-update. Third-party marketplaces start
  with it off.
- **By hand.** In `/plugin`, open **Marketplaces**, select
  `software-create-kit`, and choose **Update marketplace**: it refreshes the
  listing and updates every plugin you installed from it. From the shell,
  `claude plugin update <plugin>@software-create-kit` updates one plugin.

To move a latest install to a release, remove the marketplace and add it again
with `#<release>`, as [above](#on-a-release).

## License

MIT — see [LICENSE](LICENSE).

The lead-session subagents in `.claude/agents/` (`research`, `builder`,
`reviewer`) come from Brad Bonanno's *Give Fable a team* guide and are used with
his permission: [youtube.com/@bradbonanno](https://youtube.com/@bradbonanno).
The MIT licence above does not extend to them.

[^1]: `claude-kit` is this marketplace's predecessor. If you installed it,
    remove it before installing software-create-kit.

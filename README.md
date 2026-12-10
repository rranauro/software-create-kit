# software-create-kit

A [Claude Code](https://claude.com/claude-code) plugin marketplace for taking
work from "we should probably do something about X" to a merged PR and a
cleaned-up worktree. Its skills are written to the
[Agent Skills](https://agentskills.io) open standard, and the kit has been used
with Claude Code on very large Ruby on Rails projects. Add it, install the
plugins you want, and ask Claude what they do.[^1]

```
/plugin marketplace add rranauro/software-create-kit#<release>
```

Put a tag from [Releases](https://github.com/rranauro/software-create-kit/releases)
in place of `<release>`: the newest one, unless you have a reason to pick
another. [Staying current](#staying-current) has the other line, which follows
every merge.

| Plugin | What it does | Install | Depends on |
|---|---|---|---|
| [plan](plugins/plan/) | Think a topic through with a person, pressure-test it, settle its terms, and end in lean tickets or a written summary | `plan@software-create-kit` | — |
| [build](plugins/build/) | Take one GitHub ticket, by its number, to an open PR in its own worktree; walk the branch in the running app; reclaim the worktree | `build@software-create-kit` | plan, core, review |
| [review](plugins/review/) | Two independent votes on whether a person must look at a pull request before it is approved | `review@software-create-kit` | core |
| [core](plugins/core/) | Read what a project says about how the kit runs there: its rules, gates, working files, design skills and ticket records | `core@software-create-kit` | — |
| [pr-upkeep](plugins/pr-upkeep/) | Keep your own PR moving: answer its review comments, resolve a merge conflict, arm auto-merge | `pr-upkeep@software-create-kit` | — |
| [hygiene](plugins/hygiene/) | Periodic upkeep: rank an area's misshapen objects, prune the spec suite, and file what it finds as tickets | `hygiene@software-create-kit` | core, plan |
| [rails](plugins/rails/) | The Rails design axes: where behavior belongs, object shape, and whether an RSpec example is load-bearing or excludable | `rails@software-create-kit` | — |

Install one with `/plugin install <plugin>@software-create-kit`; its
dependencies come with it. The kit needs **GitHub** (via `gh`) and **git
worktrees**.

## Set up a project

Every setting has a default, so a project can start with none. This is the
minimum worth doing first; each plugin's README lists the rest under
**What it reads in `CLAUDE.md`**.

### Plugins that need no setup

`core`, `review` and `pr-upkeep` run on their defaults. `plan` does too, but
with no tracker named it hands tickets back as text instead of filing them.
`build` and `hygiene` file tickets and apply labels, so they want the
configuration and the labels below.

### Run `/core:setup`

Run `/core:setup` in the project. `core` comes with `build`, `review` and
`hygiene`, or install it alone. It reads what the project already states — its
tracker, its test, lint and security commands, its glossary and ADRs, the
design skills the session has — and prints a `CLAUDE.md` block to paste and the
`gh label create` commands for the kit labels the repo lacks. It writes nothing
and creates nothing. Then set up worktrees, [below](#worktrees).

The next two steps are the same by hand, for a project that would rather not
run it.

### Create the labels

The kit applies labels but never creates one
([Labels](docs/labels.md) says why). By hand, create them once, in the
project's repo:

```sh
gh label create kit-hold --description "A person merges this PR, not auto-merge"
gh label create kit-blocked --description "Waiting on something outside the work"
gh label create user-experience --description "Accepted by someone looking at the result"
gh label create ready-for-human --description "For a person to take, not an agent"
gh label create technical-debt --description "Accepted as behaviour preserved"
gh label create improve-codebase --description "Filed by the architecture scan"
gh label create epic --description "The parent the slices were cut from"
```

`bug` and `enhancement` come with every GitHub repo. A project that already has
its own names for these roles says so in `CLAUDE.md` — "we use `Type: Bug`, not
`bug`", or "we don't use `epic`" — and the kit reads and writes those instead.

### Start a `CLAUDE.md`

By hand, add to the project's `CLAUDE.md` and edit to fit:

```markdown
## Tickets
tickets: GitHub issues on <owner>/<repo>

## Design skills
- placement: `rails:behavior-placement`
- codebase design: `rails:rails-codebase-design`
- load-bearing tests: `rails:rails-load-bearing-specs`

## Glossary and ADRs
glossary: GLOSSARY.md
adr: docs/adr

## Working files
- tmp: `tmp/`
```

- **Tickets** — where `plan` and `build` file; see [plan](plugins/plan/README.md#what-it-reads-in-claudemd).
- **Design skills** — the Rails skills shown; a project on another stack names
  its own, or drops the section. See
  [rails](plugins/rails/README.md#design-skills-a-project-configures).
- **Glossary and ADRs** — where domain modeling reads and writes them; see
  [plan](plugins/plan/README.md#what-it-reads-in-claudemd).
- **Working files** — where the kit keeps scratch files and review output; see
  [core](plugins/core/README.md#what-it-reads-in-claudemd).

### Worktrees

Run `/build:setup-worktrees` in the project. It reads how the project makes a
worktree and runs its app, and prints a `## Worktrees` section to paste; it
writes nothing. [Worktrees](docs/worktrees.md) walks through it.

### Everything else

Each plugin's README lists every section it reads:
[plan](plugins/plan/README.md#what-it-reads-in-claudemd) ·
[build](plugins/build/README.md#what-it-reads-in-claudemd) ·
[review](plugins/review/README.md#what-it-reads-in-claudemd) ·
[core](plugins/core/README.md#what-it-reads-in-claudemd) ·
[pr-upkeep](plugins/pr-upkeep/README.md#what-it-reads-in-claudemd) ·
[hygiene](plugins/hygiene/README.md#what-it-reads-in-claudemd) ·
[rails](plugins/rails/README.md#what-it-reads-in-claudemd).

## What this solves

Orchestrating AI coding agents on a significant software project takes
structured planning and review, not just capable models. Once a person plans
with the agent and the agent then builds and reviews large features unattended,
the bottleneck moves from writing code to judging it. software-create-kit lets
agents do what they do best and leaves developers what only they can give: the
architecture, and the human judgement modern software requires.

The kit borrows and adapts ideas and skills from
[mattpocock/skills](https://github.com/mattpocock/skills): grilling a direction
before committing to it, domain modeling (a glossary and ADRs), cutting a plan
into tickets, the architecture scan, and the PR review. The plan, hygiene and
review READMEs record each fork and what it changes
([Vendoring](plugins/plan/README.md#vendoring)).

The kit was built on Ruby on Rails projects, and it is modular: the pieces that
assume Rails or RSpec are few, and a project chooses or replaces them.

- **The [`rails`](plugins/rails/) plugin's design skills** — where behaviour
  belongs, codebase design, and which RSpec examples are load-bearing. Nothing
  calls them by name: the project's `## Design skills` section
  ([Design skills a project configures](plugins/rails/README.md#design-skills-a-project-configures))
  names a skill or agent for each of the three roles, and a role it leaves out
  is the reader's own judgement.
- **[`hygiene`](plugins/hygiene/)'s spec pruning** reads an RSpec suite
  (`*_spec.rb`, grouped by the project's `## Spec groups`). Its architecture
  scan takes its vocabulary from the `codebase design` role.
- **The [`build`](plugins/build/) plugin's shape reviewer** reads the diff's
  Ruby and Stimulus controller files, and judges them through the `placement`
  and `codebase design` roles.

A TypeScript or React project leaves `rails` uninstalled, names its own skills
for the roles it has them for in `## Design skills`, and skips spec pruning.
Test, lint and security commands come from the project's own rules, manifest or
CI, whatever the stack.

## Staying current

The kit carries no version number: the installed commit is the version
(`claude plugin list` shows it where a number would otherwise be). Install it
from GitHub, not from a local clone, on one of two lines:

- **A release (recommended).** Added with `#<release>` as above, the install
  stays on that release's commit. Updating it, by hand or automatically, finds
  nothing newer, so auto-update is safe to leave on. Each release's notes on
  [Releases](https://github.com/rranauro/software-create-kit/releases) say what
  changed since the one before.
- **Latest.** Added without a ref, the install follows `main` and receives every
  merge, a rewritten skill included:

  ```
  /plugin marketplace add rranauro/software-create-kit
  ```

On the latest line, Claude Code's own update controls apply:

- **Automatically.** Run `/plugin`, open **Marketplaces**, select
  `software-create-kit`, and enable auto-update. Third-party marketplaces start
  with it off.
- **By hand.** In `/plugin`, open **Marketplaces**, select
  `software-create-kit`, and choose **Update marketplace**: it refreshes the
  listing and updates every plugin you installed from it. From the shell,
  `claude plugin update <plugin>@software-create-kit` updates one plugin.

**Moving to a newer release.** Read its notes, then remove the marketplace, add
it again at the new tag, and install your plugins again, each at the scope you
had it in. Removing a marketplace uninstalls every plugin installed from it, so
note which ones you had first:

```
/plugin marketplace remove software-create-kit
/plugin marketplace add rranauro/software-create-kit#<new-release>
/plugin install <plugin>@software-create-kit
```

The same steps, without a ref, move a release install to the latest line, or,
with one, a latest install to a release.

However a plugin changed — installed, updated or moved — run `/reload-plugins`
to load it into a running session; a new session loads it anyway.

## License

MIT — see [LICENSE](LICENSE).

The lead-session subagents in `.claude/agents/` (`research`, `builder`,
`reviewer`) come from Brad Bonanno's *Give Fable a team* guide and are used with
his permission: [youtube.com/@bradbonanno](https://youtube.com/@bradbonanno).
The MIT licence above does not extend to them.

[^1]: `claude-kit` is this marketplace's predecessor. If you installed it,
    remove it before installing software-create-kit.

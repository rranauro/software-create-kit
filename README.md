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

## What this solves

Orchestrating AI coding agents on a significant software project takes
structured planning and review, not just capable models. Once a person plans
with the agent and the agent then builds and reviews large features unattended,
the bottleneck moves from writing code to judging it. software-create-kit lets
agents do what they do best and leaves developers what only they can give: the
architecture, and the human judgement modern software requires.

The kit borrows and adapts ideas and skills from
[mattpocock/skills](https://github.com/mattpocock/skills). It assumes a Rails
stack, but it is modular: the stack-specific pieces, the `rails` plugin, can be
replaced by a project's own skills, for TypeScript or React, say.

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
- **By hand.** Run `/plugin marketplace update software-create-kit`, then
  `claude plugin update <plugin>@software-create-kit` for each plugin you
  installed.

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
with one, a latest install to a release. Either way, restart `claude` to load
the change.

## License

MIT — see [LICENSE](LICENSE).

The lead-session subagents in `.claude/agents/` (`research`, `builder`,
`reviewer`) come from Brad Bonanno's *Give Fable a team* guide and are used with
his permission: [youtube.com/@bradbonanno](https://youtube.com/@bradbonanno).
The MIT licence above does not extend to them.

[^1]: `claude-kit` is this marketplace's predecessor. If you installed it,
    remove it before installing software-create-kit.

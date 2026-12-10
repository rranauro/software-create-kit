# software-create-kit

A [Claude Code](https://claude.com/claude-code) plugin marketplace for taking
work from "we should probably do something about X" to a merged PR and a
cleaned-up worktree. Add it, install the plugins you want, and ask Claude what
they do.

```
/plugin marketplace add rranauro/software-create-kit
```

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

## Upgrading from an earlier kit

The kit used to be published as the `claude-kit` and `refactor-kit`
marketplaces. If you added either, uninstall every plugin you installed from it
— `kit`, `architect`, `reasoning`, `tickets` or any other
(`/plugin uninstall kit@claude-kit`, `/plugin uninstall <plugin>@refactor-kit`)
— remove the marketplace (`/plugin marketplace remove claude-kit` or
`refactor-kit`), then add `software-create-kit` as above and reinstall what you
use. The old copies would compete with the new ones and stop receiving updates.
A project whose checked-in `.claude/settings.json` lists either old marketplace
under `extraKnownMarketplaces`, or enables `<plugin>@claude-kit` or
`<plugin>@refactor-kit` under `enabledPlugins`, changes those to
`software-create-kit`.

The kit registers no hooks. If that `.claude/settings.json` registers a hook
under an earlier kit's `hooks/` folder, remove the entry: the file is gone, so
the hook fails on every Bash call until you do.

## Following `main`

The kit carries no version number, so the plugin's version is the commit it was
installed from, and every merge to `main` counts as an update. To keep a machine
on the latest `main`:

1. Install it from GitHub as above. Don't use a local clone.
2. Turn on auto-update for the marketplace: run `/plugin`, open
   **Marketplaces**, select `software-create-kit`, and enable auto-update. Third-party
   marketplaces start with it off.
3. After a merge, restart `claude` or run `/reload-plugins`.

`claude plugin list` shows the installed commit where a version number would
otherwise be.

**Releases** are git tags on `main`, added by hand when a point is worth naming:
`git tag v0.12.0 && git push origin v0.12.0`. Installs ignore tags.

## Documentation

| | |
|---|---|
| [Why I built this](docs/why.md) | The reasoning behind the design commands, the review loop, and what orchestration adds over technique |
| [Where a piece stops](docs/stops.md) | Every point where a kit piece stops for a person, and why a person is needed there |
| [Hooks](docs/hooks.md) | Why a commit gate is a hook and not a command |
| [Labels](docs/labels.md) | Why every label is written after the record it stands for, and what a pass does when it cannot apply one |
| [Companion skills](docs/companion-skills.md) | The upstream skills forked into the kit — mattpocock/skills — and how each fork tracks its upstream |
| [Editing the kit](docs/editing-the-kit.md) | Which half of the payload a restart applies to, and the rules for descriptions and model pins |

## License

MIT — see [LICENSE](LICENSE).

The lead-session subagents in `.claude/agents/` (`research`, `builder`,
`reviewer`) come from Brad Bonanno's *Give Fable a team* guide and are used with
his permission: [youtube.com/@bradbonanno](https://youtube.com/@bradbonanno).
The MIT licence above does not extend to them.

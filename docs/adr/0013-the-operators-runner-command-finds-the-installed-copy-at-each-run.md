# The operator's runner command finds the installed copy at each run

Superseded: the kit no longer ships the `ship-startable` runner, its launcher or
the installed-copy lookup. Nor, since [ADR 0020](0020-a-ticket-is-led-to-its-pr-and-a-person-reclaims.md), does it work a backlog unattended:
a person names each ticket to `build:start-ticket`, inside a session that has
already loaded the installed kit, so there is no command outside Claude Code
for an update to leave behind. The refusal of a plugin-root `bin/` below still
holds, and `scripts/lint.sh` still enforces it. The rest is kept for the
reasoning, not as a rule.

Every merge to `main` is a kit release (ADR 0006), and each install lands in a
new directory of the plugin cache named for its commit. The old directories
stay on disk and Claude Code keeps no link to the current one. The runner loads
the kit it was launched from, so whatever the operator saved to reach it keeps
working after an update — on the old commit's prompts, with nothing to say so.
One machine can also hold several installed copies at once, one per scope and
project, at different commits.

We decided the operator's command is a fixed launcher, `ship-startable` in
`~/.local/bin`, written once by `ship-startable.sh --install-command`. It names
no copy. On every run it reads Claude Code's install record
(`claude plugin list --json`, asked from the repository's top level) for the
copy installed for the current repository and starts that copy's runner, marked
as launched. The runner, which does update with the kit, resolves again for its
own `--repo` and hands the run over at most once. The launcher holds nothing
else, because it is the one piece an update never replaces.

The precedence — the copy installed for that exact project, then the user's,
and a refusal when one level names two different copies — was chosen, not
observed: Claude Code does not document which copy an interactive session loads
when the kit is installed at both scopes. If it comes to, the rule follows it.

## Considered Options

**A plugin-root `bin/`.** Claude Code adds it to `PATH` — the agent's Bash
`PATH`, not the operator's terminal, so it gives the operator no command. And
claude.ai and Cowork refuse to install a plugin that has one, so it would cost
the kit those installs. `scripts/lint.sh` fails on one.

**A `latest` symbolic link into the cache.** Claude Code keeps none. One the
kit maintained would be repointed by whichever copy ran last, so a stale runner
would point it at itself — the failure it was meant to cure.

**A path the operator saves to the runner**, which is what the docs said
before. It pins one commit's copy, and that copy keeps running from the cache
after every update. Having the runner check itself does not rescue it: the
operator still saves a path, copies older than the check carry none, and the
path breaks outright when its copy leaves the cache.

**A shell function in the operator's rc file.** The logic would sit in a file
the kit can neither update nor test, and it cannot see `--repo`.

## Consequences

Only a run the launcher started is checked. A runner started by path — from a
clone, say — ships on the kit it lives in, as it always has.

The launcher is as old as the last time setup ran. Its lookup can only grow
stale where the install record's shape changes, and rerunning setup from a
current copy rewrites it.

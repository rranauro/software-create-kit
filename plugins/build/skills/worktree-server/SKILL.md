---
name: worktree-server
description: The format of a project's `## Worktrees` section, and the rule for when a kit pass boots and stops a worktree's server with `worktree-server.sh`. Use when a kit step boots, asks after or stops a worktree's server, or reads what a `## Worktrees` line means — not for a dev server a person asks to start.
user-invocable: false
license: MIT — Copyright (c) 2026 Ron Ranauro, https://github.com/rranauro/software-create-kit
---

# Worktree Server

What a project's `## Worktrees` lines mean, and when and how a pass boots and
stops a worktree's server from them. The section is found in the project's
rules; `/build:setup-worktrees` drafts it for the owner.

## The lines

This is the one statement of the section's format and of what each line means;
every kit prompt that reads `## Worktrees` comes here for it.

```markdown
## Worktrees
- remove: `just del-worktree <branch>`
- server: `bin/dev`
- url: `http://<branch>.localhost`
- stop: `bin/dev-stop <path>`
```

Every line is optional. A project declaring none of them gets git's own
teardown and no server. How a worktree is made and wired is not a line here:
it is Claude Code's declarations, which `/build:setup-worktrees` drafts. A
`reclaim` line a project declared earlier is no longer read: nothing in the kit
sweeps worktrees on its own.

**How a command line is called.** The declared line is the call: `<branch>` and
`<path>` are replaced by the worktree's branch and absolute path, and nothing
else is passed. A `remove` line naming neither placeholder gets the
branch appended as its one argument; a project wanting the path writes
`<path>`. A `server`, `stop` or `url-command` line naming neither gets nothing
appended, since it runs from inside the worktree. Shell quotes group an
argument, but the line is never run through a shell, so pipes, `&&` and
variables are passed through as literal text.

- **remove** — tears one down, in place of `git worktree remove`. Often does
  more: a recipe that also unlinks a dev proxy is the common case, and skipping
  it leaves a dangling link nothing will ever clean up. Its non-zero exit is a
  refusal that holds the worktree and its branch.
- **server** — boots the app for one worktree.
- **url** — where that server answers, with `<branch>` and `<path>` substituted
  and nothing else. The kit never derives a port or a hostname, so a port per
  worktree and a subdomain proxy are both just a URL the project writes down.
- **url-command** — for an address the project computes rather than writes
  down, such as a port derived from the ticket number: a command of the
  project's own whose output gives where the server answers. Called from inside
  the worktree; the first non-empty line it prints, trimmed, is the URL, taken
  as printed. **Where both are declared, `url` is the address and the command
  never runs.** Wherever a prompt says the worktree's address, it means
  whichever of the two the project declares.
- **stop** — stops that server and leaves the worktree standing. Every boot
  needs it: a pass stops the server it booted when its step is done.

`server` needs `remove`, and an address — `url` or `url-command` — beside it,
or nothing boots: `remove` is the only teardown the kit runs for a server that
lives as long as its worktree, and with no address there is nothing to ask
whether it already answers. *The worktree's server* below says when a server
boots.

## The worktree's server

This section is the one statement of when the kit boots a worktree's server and
how; every other prompt that boots one comes here for it. The lines it reads —
`server`, `url`, `url-command`, `stop`, `remove` — and how each is called are
*The lines* above.

**A project declaring no `server` boots nothing**, anywhere.

**A pass boots a server only for the step that needs it, and stops it with the
project's `stop` line when that step is done.** The steps that need one are a
PR body's screenshot capture, a PR review's probe, and a walk in the running
app; every other step boots nothing. Where a person walks the running app, the
step is the session, so the server lives as long as the session does. A process must
never outlive the step that needed it, on a machine nobody may be at. The rule
is this section's to keep: the session's own permissions decide only whether a
call runs, not whether a pass should make it. Whether a server boots turns on
the declaration and the step. No label enters into it — `kit-hold` included.

**No `remove`, no `stop`, no boot.** The kit never stops a server itself: the
project's `stop` ends the step's server, and its `remove`, which reclaim runs,
tears the worktree down. The script refuses a server with no `remove`, and a
boot with no `stop`, so pass each declared line, or `''` when there is none,
and let it say so.

A project declaring `server` with neither `url` nor `url-command` gets nothing
booted either, and is told it needs one: with no URL there is nothing to ask
whether it already answers.

**A computed address is asked of the project's command on every boot.** Pass
`--url-command '<url-command line>'` in place of `--url` in each call below,
and the script runs the command in the worktree and asks and boots at the
address it gives. A pass's stop uses the address its own boot recorded, and
runs no command.

### A pass's own server

**Forget, as a pass takes a worktree up.** One call drops any server mark on
it. That is the worktree step of a ticket's build, and of a walk in the running
app: each is the whole run on its worktree, so only that step forgets, and a
later step never drops a mark its own run left after a stop that failed.

```
${CLAUDE_PLUGIN_ROOT}/agent-scripts/worktree-server.sh forget --path <worktree>
```

A mark records a server a pass booted for itself, so that pass's stop stops it.
One an earlier pass left when it died would make this pass's stop stop a server
it never booted. Keep it one call, as written — a command that nests another
matches no simple allow rule, and a run nobody is answering cannot approve it.

**Make it answer, after wiring.** Run this once Claude Code has made and wired
the worktree, since an app missing its credentials boots into an error:

```
${CLAUDE_PLUGIN_ROOT}/agent-scripts/worktree-server.sh --server '<server line>' --url '<url line>' --remove '<remove line>' --stop '<stop line>' --branch <branch> --path <worktree>
```

Keep every value single-quoted, as written, so a session's allow rule for the
call matches it the same way each time. It asks the URL first and boots only
when nothing is listening there, so calling it on a worktree whose server is up
is free and never starts a second one — which is why a step that needs the
server calls it every time rather than remembering what was running. It prints
one record:

- `answering` / `booted` — the server is up at the URL it names. Say which.
- `not-answering` — it booted, or found a server that took the connection,
  but nothing answered in time. Say so with the
  log path it names; the worktree is still usable, and the server may only be
  slow.
- `not-started` — the line did not parse or the command did not run. Quote the
  reason.
- `no-remove` — nothing was booted. Say the project needs a `remove` line in
  `## Worktrees` that stops the server and removes the worktree.
- `no-stop` — nothing was booted, since nothing could stop it. Say the project
  needs a `stop` line in `## Worktrees`.
- `no-url` — the `url-command` gave no address, so nothing was asked or
  booted. Quote the reason; it names the command.

None of these stops the pass. A server that does not come up is the person's to
look at, and the work in the worktree does not depend on it.

Only a server this boot started is marked as the pass's; one already there is
used and left alone, answering or not. A server that takes the connection but
is slow to reply is already there, so nothing is launched. One not yet
listening cannot be told from no server by its address, so the line is
launched — and where it exits non-zero before anything answers, it started
nothing and is not marked. A start command that exits 0 on a server already
running is the one case left: from outside it looks like one that started a
server, so the pass's stop would stop it.

**Stop it when the step is done**, however the step ended, with the same call
and a leading `stop`:

```
${CLAUDE_PLUGIN_ROOT}/agent-scripts/worktree-server.sh stop --url '<url line>' --stop '<stop line>' --branch <branch> --path <worktree>
```

It runs the `stop` line only where the pass's mark is. The forget above drops
any mark an earlier pass left as this one takes the worktree up, so from then on
a mark is this pass's own, and a later pass never stops a server an
earlier one left. It prints `stopped`, or
`none` where the pass started nothing, and reports a failure as
`still-answering` with the log, or as `stop-failed` with its reason. A failure
keeps the mark, so a later stop by the same pass tries again. Calling it twice
costs nothing, so a pass may call it again however it ends. **A call the session's permissions refuse** booted nothing and has nothing to stop: read it
as `none`, never as a failure.

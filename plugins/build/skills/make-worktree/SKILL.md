---
name: make-worktree
description: Make a worktree on a named branch with a given checkout — Claude Code makes it under `.claude/worktrees/` and wires it as the project declares — and hand back its path. Use when a kit step needs a worktree made on a named branch with a given checkout; not for drafting a project's `## Worktrees` section, booting a worktree's server, or reclaiming one.
user-invocable: false
license: MIT — Copyright (c) 2026 Ron Ranauro, https://github.com/rranauro/software-create-kit
---

# Make a Worktree

Every kit prompt that makes a worktree makes it here, naming `<branch>` and the
checkout.

1. `git fetch origin` the refs the checkout needs.
2. `EnterWorktree` with name `<branch>`: Claude Code makes it under
   `.claude/worktrees/` and wires it as the project declares —
   `.worktreeinclude`, `worktree.symlinkDirectories`, a WorktreeCreate hook.
3. In it, run the checkout, then `git branch -D worktree-<branch>` (none there,
   as under a WorktreeCreate hook, is fine), and take `pwd` as `<worktree>`.
4. `ExitWorktree` with `keep`. Its message names the deleted branch; git is
   right.

Claude Code's own cleanup never sweeps it.

## Without `EnterWorktree`

Where `EnterWorktree` is unavailable (from a subagent with a cwd override,
already in a worktree, or a setting blocks it) or refuses the name (letters,
digits, `.` `_` `-` `/`, ≤ 64 characters), make it with
`${CLAUDE_PLUGIN_ROOT}/agent-scripts/worktree-make.sh --name <branch>`, adding
`--session-id <id>` where the session's id is known. It makes the worktree
under the main checkout's `.claude/worktrees/`, or where the project's
WorktreeCreate hook puts it, and wires it from the same declarations Claude
Code reads — that hook, or `.worktreeinclude` and
`worktree.symlinkDirectories`. It prints one tab-separated record and exits
non-zero on `unwired` as well as `failed`, so read the record, not the exit
status:

- `wired` or `plain`, then the path: in that path, run the checkout, then
  `git branch -D worktree-<branch>` as in step 3 (none there is fine), and take
  `pwd` as `<worktree>`.
- `unwired`, the path, then the reason: some declared wiring was not applied.
  Do as for `wired`, and hand the reason back with `<worktree>`, so the caller
  knows before anything builds there that a gate may fail on what is missing.
  On a ticket's run, record it as an assumption.
- `failed`, then the reason: no worktree was made. Say why and stop.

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

Claude Code's own cleanup never sweeps it. Where `EnterWorktree` is unavailable
(already in a worktree, or a setting blocks it) or refuses the name (letters,
digits, `.` `_` `-` `/`, ≤ 64 characters), run the checkout in
`git worktree add --detach .claude/worktrees/<branch>` instead. That one is
unwired: say so, and on a ticket's run record it as an assumption.

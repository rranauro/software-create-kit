---
name: setup-worktrees
description: Print a proposed `## Worktrees` section for this project, drawn from what it contains, for the owner to paste into its instructions. Writes nothing.
disable-model-invocation: true
license: MIT — Copyright (c) 2026 Ron Ranauro, https://github.com/rranauro/software-create-kit
---

Draft the `## Worktrees` section this project's instructions could carry, and
print it. The owner reads it and decides what goes in.

**Arguments:** `$ARGUMENTS` — none.

How a project's worktrees are served and removed is the project's business,
and the kit takes it from one place: a `## Worktrees` section in the project's
instructions — load, through the Skill tool, the skill that finds what a project's rules say. How they are made
and wired is Claude Code's: the kit has it make each one, and Claude Code wires it from the project's own declarations —
a `.worktreeinclude`, `worktree.symlinkDirectories` in its settings, a
WorktreeCreate hook. A project that declares nothing gets a worktree under
`.claude/worktrees/` holding only what git tracks, and no server. This skill
is how an owner drafts both once, rather than every pass guessing them.

**Only a person starts this**, by typing it. No model, no handoff and no
scheduled pass runs it: what it proposes are commands the kit
will later run on the project's behalf, and a pass that drafted its own would
be granting itself them.

**It writes no file and changes nothing in the project.** It reads, and it
prints. It runs no recipe it finds, installs nothing, creates no worktree, and
never edits `CLAUDE.md`, `CLAUDE.local.md`, `AGENTS.md`, `.worktreeinclude` or
`.claude/settings.json` — the owner adds what they want themselves, because
what goes into their instructions and settings is theirs to decide.

---

## Step 1 · `survey` — Read what the project has

From the main checkout (the first `worktree` line of
`git worktree list --porcelain`), read — never run — each of these:

- **Worktree recipes.** A `justfile`, `Makefile`, `Taskfile`, `bin/` or
  `scripts/` entry that creates or removes a worktree, or stops one's server.
  A create recipe is a WorktreeCreate hook's to run; note what it does beyond
  `git worktree add` — installs dependencies, copies runtime files.
- **A dev-server command.** `bin/dev`, a `Procfile.dev`, a `package.json`
  `dev` script, or the equivalent the project documents. Note where it says
  the app answers — a fixed port, a per-branch hostname, a port it computes.
- **Gitignored files the app needs to boot**, present in the main checkout:
  `.env*`, encrypted credentials and the key that opens them, a local config
  file the boot reads. `git status --ignored --short` lists what is ignored;
  read the app's boot path to tell which of those it needs.
- **Dependency directories**, installed in the main checkout and gitignored —
  `node_modules`, including nested ones such as a local MCP server's, vendored
  bundles.
- **A `## Worktrees` section already there**, in any file the project's rules
  are read from — `CLAUDE.md`, `CLAUDE.local.md` or `AGENTS.md`, toplevel or a
  sub-project's.
- **Claude Code's declarations already there** — a `.worktreeinclude` at the
  repository root, `worktree.symlinkDirectories` and any WorktreeCreate hook in
  `.claude/settings.json`.

## Step 2 · `print` — Show the proposal

First load, through the Skill tool, the skill that says what a `## Worktrees` line means, and fill
and explain each line from it.

Print, to the console, in this order:

1. **The proposed section**, as a fenced `markdown` block ready to paste, each
   line filled from what Step 1 found. Leave out a line Step 1 found no basis
   for, and say beneath the block which you left out and why — "no remove
   recipe found, so the kit will use `git worktree remove`". An empty proposal
   is an answer too: no server, and git's own teardown.
2. **What each line in it means**, in a sentence each, as the section's format
   states it.
3. **Claude Code's declarations**, each as a proposal beside the section, or
   "none needed" and why:
   - **A `.worktreeinclude`** at the repository root for the gitignored files
     the app needs at boot. It is gitignore syntax, and only a file that
     matches it *and* is gitignored is copied into a new worktree — both
     halves of encrypted credentials, since the ciphertext is useless without
     its key.
   - **`worktree.symlinkDirectories`** in `.claude/settings.json` for the
     dependency directories, nested ones included, so a worktree links the
     main checkout's install rather than copying or reinstalling it.
   - **A WorktreeCreate hook**, only where the project has a create recipe of
     its own: the hook runs it and prints the new worktree's absolute path as
     the last line of its stdout. A hook replaces `.worktreeinclude` handling,
     so where there is one it copies those files itself; say so, and fold the
     `.worktreeinclude` proposal into it.
4. **Where a section or a declaration already exists**, show it beside the
   proposal, name the file it is in, and say line by line what differs.
5. **How to add it.** Paste it into `CLAUDE.md` at the repository root, or a
   sub-project's when the worktrees are that project's; into `AGENTS.md` for a
   project whose agents read that; or into `CLAUDE.local.md` for a setting that
   is one developer's own. Which file wins where two carry the section is
   the project's rules' to say: the nearer file, and at one level
   `CLAUDE.local.md` over `CLAUDE.md` over `AGENTS.md`. The declarations go where step 3
   names. Say plainly that this skill wrote nothing, and that the owner adds
   what they want themselves.

Then stop.


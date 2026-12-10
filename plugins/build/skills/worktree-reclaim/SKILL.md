---
name: worktree-reclaim
description: Reclaim git worktrees and delete their branches where GitHub accounts for the tip — one named by branch, path or PR number, or a sweep whose verdicts a person confirms. Use when a person asks to reclaim or clean up worktrees, or when a kit command hands on a person's yes to reclaim one; a person reaches it as `/build:worktree-reclaim`. Nothing runs it unasked.
license: MIT — Copyright (c) 2026 Ron Ranauro, https://github.com/rranauro/software-create-kit
---

# Worktree Reclaim

Reclaiming a worktree at one cardinality and at many is the same act, so it is
one skill. An optional target — a branch, a worktree path, or a PR number —
selects a single worktree; no target sweeps. A PR number names its review
worktree where a `pr-<n>-review` worktree exists; otherwise resolve
it to the PR's head branch with `gh pr view <n> --json headRefName`.

## Only a person reclaims

**Nothing reclaims a worktree unless a person asks.** A project's own
worktrees, a person's, and Claude Code's own share the repository and, under
the default layout, the same `.claude/worktrees/` directory, and nothing outside
a worktree can tell a ticket in flight from one stopped or abandoned. So a
reclaim is either a target a person named, or a sweep whose verdicts a person
saw and confirmed. `docs/adr/0020-a-ticket-is-led-to-its-pr-and-a-person-reclaims.md`
says why.

**A named target, or a sweep a person confirms, reaches any worktree** and
reclaims it once it is free. The person is the one deciding, and the branch
rule below is unchanged by who made the worktree.

**The mechanical half is not written here.** `worktree-reclaim.sh` in
this plugin does the inventory, the verdicts, and the acting, because those are
deterministic and a paragraph of instructions cannot be asserted against a
throwaway repository. `tests/worktree-reclaim.sh` is where the behaviour is
pinned. What this skill owns is the judgement the script cannot make and the
report a person reads.

## Two decisions, three tests

**Reclaiming the directory and deleting the branch are separate**, and conflating
them is what made the old commands frightening.

A worktree is a checkout. Removing one loses nothing a branch still holds, and
restoring it is a single `git worktree add`. That is what lets a person reclaim
a free worktree with no PR at all: its directory goes, and its branch is a
separate question.

So **freeness is about work, not about occupancy.** Uncommitted changes hold a
worktree, and so does a `git worktree lock`, which is somebody saying out loud
that they are in there. A shell or an editor sitting in the directory does not:
what it would lose is a checkout that comes back in one command, and treating it
as a hold would defer every sweep behind a terminal somebody forgot to close.
Lock the worktree if you need it kept: a lock holds however old it is, on a
target and in a sweep alike.

**A branch is deleted only where GitHub accounts for its tip** — the local tip
commit is itself associated with a merged or closed PR, or, for a branch that
never had a PR, the tip is present on a remote ref. Where the answer is no,
including when GitHub could not be reached, the branch stays and is reported.
`docs/adr/0002-branch-deletion-is-gated-on-remote-accounting.md` carries the
argument and the alternatives it beat; do not re-derive it here.

## Phases

`layout` → `inventory` → `verdicts` → `act` → `report`.

### 1 · `layout` — who owns worktrees here

Read the project's `## Worktrees` section — load, through the Skill tool, the skill that finds what a
project's rules say — and load, through the Skill tool, the skill that says what a `## Worktrees` line means and
how a declared command line is called. A project declaring
nothing gets `git worktree remove`. Never infer a remove command from a
`justfile` recipe or a `make` target.

Two things become flags:

- **A declared `remove` line**, passed as `--remove-cmd` exactly as the project
  declared it, placeholders and all. It **replaces** `git worktree remove`
  rather than preceding it — it already runs one, and what it adds around that
  (proxy links, generated config, registered subdomains) is precisely the part
  the kit cannot reconstruct. **A non-zero exit is a refusal, and it stands.**
  The project's teardown is checking something the kit cannot see — migrations
  still applied to a shared database, a process still running — so the script
  holds the worktree and its branch, even where the directory is already gone,
  and the report quotes the command's own output: that output is the only
  record of why it refused. A project with a worktree server stops it here, in
  its `remove`. With no `remove` line, the script runs `git worktree remove`.
- **The sweep rule below**, which decides whether you may name a
  `--worktree-root`.

**The sweep rule.** `git worktree remove` deletes tracked files only. Untracked
paths — caches, logs, build output — survive it, and `git worktree prune` never
touches a directory. So husks accumulate, and something has to delete them.
What makes deleting one safe depends entirely on the layout, and the two cases
are not interchangeable:

- **A worktree under `.claude/worktrees/`.** The directory holds
  nothing but worktrees, but not only the kit's: Claude Code puts its own agent
  and session worktrees there too. A directory there that `git worktree list`
  doesn't name is a husk, and nothing says whose. So pass that directory as
  `--worktree-root`: listing it is safe, and deleting the difference is the
  person's call, made when they confirm the sweep (`--all`).
- **A worktree outside it — a layout the project chose**, such as a
  WorktreeCreate hook's. Assume nothing. Sibling layouts like
  `../<repo>-<branch>` put worktrees in the same parent as unrelated checkouts, and a directory diff there proposes deleting other
  people's repositories. **Never list a directory the kit did not place**: pass
  no `--worktree-root`, so the script removes only paths `git worktree list`
  named before the removal. A declared `remove` cleans up after itself.

Either way, a husk is cleared with `chmod -R u+rwX <path>` before `rm -rf`, as
the script does: an app booted in the worktree leaves cache files whose writer
marked them read-only, and `rm -rf` aborts partway on those, replacing a big
husk with a smaller one. `u+rwX` rather than `u+w` — a directory left
non-traversable cannot be descended into to delete what is under it, so the
sweep fails on the directory itself. `X` adds execute to directories only,
never to files.

**Per-directory daemons are not this skill's business.** Which daemons a checkout
runs is a property of the project, and the kit cannot verify a list it holds on
the project's behalf. A project that needs a language server or test daemon
stopped does it in its own remove command.

### 2 · `inventory` and 3 · `verdicts` — run the script

```
${CLAUDE_PLUGIN_ROOT}/agent-scripts/worktree-reclaim.sh --repo <main-checkout> (--target <branch|path> | --all) \
  [--worktree-root <dir>] [--remove-cmd <cmd>]
```

A sweep passes `--all`, so the person sees every worktree. The script refuses a
run that names neither.

Without `--act` it changes nothing and prints one `verdict` record per worktree:

```
verdict<TAB>branch<TAB>path<TAB><verdict><TAB>directory-reason<TAB>branch-reason
```

The verdict is one of `reclaim`, `reclaim-keep-branch` or `hold`, and the two
reasons say how each half was decided. Read them; they are what the report is
made of.

A sweep also prints one for every local branch no worktree has checked out —
other than the remote's default branch — with an empty path and the directory
reason `no worktree`. Its worktree went some other way, so nothing else would
ever ask about it again; the branch half is decided exactly as above.

### 4 · `act`

**A named target acts at once**: the person named it. **A sweep stops here and
asks.** Show the verdicts as a table and ask whether to proceed — all of them,
or a chosen subset. A `hold` line is not filler: it is how someone notices they
left work in a worktree they had forgotten about. Then act on the answer:
`--all --act` for all of them, or `--target <branch|path> --act` for each one
chosen. With nobody there to answer, act on nothing and report the verdicts.

### 5 · `report`

Say what happened, from the records rather than from what you expected:

- `removed` / `swept` — directories reclaimed, and husks cleared.
- `branch-deleted` — with the PR or remote ref that accounted for the tip.
- `branch-kept` — **name every one, with its reason.** A branch holding commits
  GitHub never received is the outcome this whole design exists to produce, and
  it is worthless if nobody is told. These accumulate silently otherwise.
- `held` — with the reason. A `locked` reason is somebody's say-so. An
  `uncommitted work` reason names the file. A `remove command exited` reason is
  the project's teardown refusing — quote the output it carries, since that is
  the reason.
- `orphan` — husks git had stopped tracking, swept by a confirmed sweep.

If no `--worktree-root` was passed, say that husks were not swept and why, so
nobody reads a clean report as "there are none".

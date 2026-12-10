---
name: project-rules
description: Find what a project says about how the kit runs there — which files hold its rules, which one wins when two speak, how a rule in the project's own words overrides a kit default, and where a setting may be recorded. Use whenever a command or skill reads a kit section such as `## Worktrees` or `## Review sources`, before a GitHub write the kit has a default for, before reading or writing any label a prompt file names, when a step needs the base branch, or when a person asks to record a setting.
license: MIT — Copyright (c) 2026 Ron Ranauro, https://github.com/rranauro/software-create-kit
---

# Project Rules

The kit runs the way it does by default and takes direction wherever the project
states its own rules. Every reader of a kit section — `## Worktrees`,
`## Review sources`, `## Design skills` and the rest — looks it up here, so that a
rule a developer wrote somewhere reasonable is never missed by one reader and
honoured by the next.

**This is shared mechanism, not an entry point.** The section's keys and what
they mean belong to the skill that reads it; this skill owns only where the
section is found.

## Where rules live

Up to six files, all optional:

| | Tracked | Per-developer |
|---|---|---|
| **Toplevel** | `CLAUDE.md` and `AGENTS.md` at the repository root | `CLAUDE.local.md` beside them |
| **Sub-project** | `CLAUDE.md` and `AGENTS.md` in the project the work is in | `CLAUDE.local.md` beside them |

`AGENTS.md` is read because a project whose agents read it writes its rules
there, and a section written there should take effect as one in `CLAUDE.md`
does.

**The sub-project** is the nearest directory below the root, holding the paths
being worked on, that carries its own `CLAUDE.md` or `AGENTS.md` — the app in a
monorepo, such as `web/` holding the main app. The paths being worked on are the diff's, or,
before there is a diff, the ones the issue and its plan name. A repository with
one project has none, and so reads only the toplevel files. **Paths spanning two
sub-projects, or naming none, read only the toplevel files** — and say so where
the step reports, since a sub-project's rules were then not applied.

**Read `CLAUDE.local.md` from the main checkout, never a worktree.** It is
gitignored, so a fresh worktree does not have it, and its absence there says
nothing about the project. The main checkout is the first `worktree` line
of `git worktree list --porcelain`.

**Read them once per pass.** Resolve the sub-project and the main checkout, read
the files that exist, and take every section — and every sentence *Rules in the project's
own words* covers — from that read. Re-read a file only if the pass itself wrote
it.

## Which one wins

**Per section, and whole.** Find the section in each file that has it; the
winning file's section is the rule, with its lines as written. Never merge lines
from two files into one section — a merged section is a rule nobody wrote.

1. **Nearer wins.** The sub-project's files over the toplevel ones.
2. **At the same level, `CLAUDE.local.md` wins over `CLAUDE.md`, and `CLAUDE.md`
   over `AGENTS.md`.** The local file is where a developer puts what differs
   for them; `CLAUDE.md` is the file written for this harness, so where a
   project keeps both it is the one meant for the kit.

The same order settles *Rules in the project's own words* below: where two
files say different things about the same act, the winning file's sentence is
the rule.

**No file has the section → the kit's default.** A project that states no rules
sees exactly what it saw before any of them were read.

A section the reading skill says to take **from the base branch** is read from the base branch's
tracked files, never the worktree's, and from the main checkout's
`CLAUDE.local.md`. The branch is the pass's own work; the local file is the
developer's.

**Every read from the base branch goes through one script:**

```
${CLAUDE_PLUGIN_ROOT}/agent-scripts/base-show.sh origin/<base> <path> [<out>]
```

It writes the file to stdout, or to `<out>` when one is given, and exits 0 only
for a file. Anything else exits 1 with `missing: <why> <path>` on stderr. Never
`git show origin/<base>:<path>`: a lookup inside a commit does not cross a
symlink, so a project that tracks `.claude/skills` as a link to a directory
elsewhere would read as having no skill. The script has git follow links inside
the base branch's own tree, and a link that leaves the repository comes back
missing rather than followed.

The same holds for a project skill taken from the base branch, and for every
file it names. Follow the script's output as instructions rather than
invoking the skill by name — the Skill tool loads the worktree's copy. Read a
file it names with the script too, and run a script it names from a copy the
script writes outside the worktree (`<out>`), never from the worktree's path. A
file the base branch lacks is missing, not one to take from the worktree.

## Rules in the project's own words

A project does not have to use a kit heading to be heard. **Anything these files
state about how the project uses GitHub — which labels it applies, how a PR
merges, what a PR body carries, which branch work starts from — governs the
matching act, under any heading or none, and beats the kit's default for it.**
"PRs merge with a merge commit" changes the merge the kit would arm;
"never apply `bug`; we use `Type: Bug`" changes the label it would write.

Apply it before each of those acts, from the sentences the first read noted. When a
rule and a kit default conflict and the rule is clear, follow the rule and say
so where the step reports. When it is genuinely unclear which act a sentence
governs, follow the kit's default and say which sentence you could not apply;
on a run for an issue, record it as an assumption on the issue's assumptions
record, in that record's item format.

## Labels

**A label a prompt file names is the canonical name of a role** — the spelling
`GLOSSARY.md` defines, such as `bug`, `user-experience` or `kit-hold`. Before
reading or writing one, take the project's spelling from what its rules say,
however they say it: "our bugs are `Type: Bug`", a table, a list under any
heading. That is the project's label mapping; there is no other, and it comes
from the pass's one read above — never re-read for a label.

- **The project names its own label for the role** → read and write that one,
  wherever the prompt file says the canonical name: a `--label` filter, an
  `--add-label`, a check of what a PR or issue carries.
- **The project says it has none** → skip the label. Do not write it, query on
  it, or wait for it. Where the label carries a decision, the step that makes
  the decision says what happens without it; the decision itself never loosens
  because its mark was skipped.
- **The project says nothing about it** → the canonical name, exactly as before
  any rules were read.

Say where the step reports which labels were translated or skipped. A reader
asks for a label "in the project's spelling" and states only what its decision
does without the label.

## The base branch

`<base>` is the branch a ticket's worktree is cut from and every diff, log and
pull request is taken against. Resolve it once per pass, taking the first that
answers:

1. **The branch the project's rules state**, under any heading — the rule above.
2. **The remote's default branch:**
   `git symbolic-ref --quiet --short refs/remotes/origin/HEAD`, with `origin/`
   stripped. A clone sets that ref; a checkout built with `git remote add` may
   not, so where it is unset ask the host:
   `gh repo view --json defaultBranchRef -q .defaultBranchRef.name`.
3. **`main`.**

Writing `main` where `<base>` belongs breaks a `master`, `develop` or `trunk`
project silently. `origin/main` does not exist there, so the worktree cannot
be cut — and where a stale `main` does exist, the diff is taken against the
wrong history and nothing errors.

## Recording a setting

**The kit offers nothing and records no setting on its own.** A setting nobody
chose is a rule the pass granted itself. Where a person asks for one to be
recorded, write the toplevel `CLAUDE.local.md` in the main checkout. The kit
never writes a tracked file to record a setting — a project that wants a rule
tracked lands it in a PR of its own.

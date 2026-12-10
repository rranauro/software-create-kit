---
name: project-gates
description: Resolve the project's own test, lint and security gates for the app each given path lives in — from its rules, manifest or CI, never assumed — and run them on those paths only, or hand the resolved commands back unrun. Use when a step resolves and runs the project's gates on the paths it is about to commit, or needs the resolved gate or test commands handed back unrun.
license: MIT — Copyright (c) 2026 Ron Ranauro, https://github.com/rranauro/software-create-kit
---

# Project Gates

Stack-agnostic: the toolchain is read from the project, never assumed. A project
that wants a gate enforced rather than remembered registers a `PreToolUse` hook
on `git commit`; this skill handles the part a hook can't — choosing which tests
cover a change, and deciding what a finding means and fixing it.

**This is shared mechanism, not an entry point.** It commits nothing. Its caller
decides what to commit, and how.

## What the caller hands it

- **The paths.** The skill gates exactly these and derives none of its own. A
  caller that is about to commit hands it its uncommitted change, tracked and
  untracked — every path `git status --porcelain --untracked-files=all` lists,
  run from the repository root — so a new file is gated and a file committed
  earlier on the branch is not. Paths are relative to the repository root, and
  a path the listing marks deleted stays in the set: *Run them* says what a
  deletion gets.
- **Resolve only**, where the caller needs the commands rather than a run — the
  test command to run named examples with, say. Resolve as *Which gates* says
  and hand back each app's directory and its commands, each with the directory
  it runs from. Run nothing.
- **No whole-app runs**, where the caller forbids them. A gate that only runs
  whole — a wrapper like `bin/ci`, or a tool that takes no file list — is then
  not run, and is reported as not run, never as passed.

It asks nothing: a gate it cannot resolve is reported, and the caller treats it
as its own rules say.

## Which gates

**Gates belong to the app a file lives in, not to the repository.** A monorepo
can keep its Rails app in `web/` with nothing at the root, and RuboCop or Brakeman
run from the root read the wrong config or find nothing to check. So before
reading any gate, sort the paths by app: a file belongs to the nearest
directory at or above it that has gates — one whose manifest names a gate's
tool (a linter, a security scanner, a test runner), or one the project's rules
or a CI step name as where gates run. Rules or a CI step that name no directory
name the root, so a repository whose only gate is a script its rules name is one
app at the root. Nearest *gateable*, not nearest, so an engine's
linter-less Gemfile does not take its files out of the app above; walk once per
directory, not per file. A single-app repository resolves every file to the
root, and nothing below changes for it.

Do not guess the toolchain. Read the project's rules and CI config once, then for
each app take its gates in this order, stopping at the first that answers:

1. The project's rules — load, through the Skill tool, the skill that finds what a project's rules say —
   if they name the
   test/lint/security commands, use those verbatim.
2. The app's manifest and its scripts — `package.json`, `Makefile`, `Gemfile`,
   `pyproject.toml`, `Cargo.toml`, `go.mod`, in that app's directory.
3. CI config — `.github/workflows/*.yml` runs the commands the project actually
   considers authoritative; read the steps whose `working-directory` is that app.

**A command taken verbatim keeps the directory its source runs it from** — the
root, or the directory the rules name, or the step's `working-directory`. Only a
command read from the app's own manifest runs from the app. A rule written as
`cd web && bundle exec rubocop` run again from `web/` looks for `web/web`.

If no app the paths touch answers, invent no command: report every gate as one
that could not run, naming the paths, and let the caller treat it as its own
rules say. Where some app answers, a file outside every app is not a
question — *Run them* reports it. A wrong command that errors is noise; a wrong
command that silently passes is worse.

## Run them

Run each app's gates from the directory *Which gates* resolved for them, on that
app's paths, with paths relative to it; a tool that takes no file list runs
once on the whole app, unless the caller forbids whole-app runs.
An app's gates never run on another app's files.

- **Tests.** Derive the target set explicitly rather than saying "the affected
  tests" and improvising:
  1. Take the app's paths the caller handed over.
  2. Map each source to its test by the project's own convention —
     `app/models/foo.rb` → `spec/models/foo_spec.rb` under RSpec, `src/foo.ts` →
     `src/foo.test.ts` under Jest, and so on. Read an existing pair to confirm
     the convention before trusting it.
  3. A path that *is* a test runs as itself. A deleted path runs nothing
     itself: a deleted source's test runs only where that test still exists,
     and a deleted test is not run.
  4. Run that set. Anything you couldn't map, say so — an unmapped source is a
     coverage gap worth naming, not a file to quietly skip.

  **Run named files and examples only — never a directory or the whole
  suite.** A path argument with no filename is the form this rule exists
  to catch; it reads as a modest widening and is where the minutes go. CI runs the
  full sweep on the PR anyway.
- **Lint/format:** run the project's linter on the paths that still exist — a
  deleted file is never linted. If it has a safe
  autofix mode, apply it, and tell the caller which files it rewrote so they are
  in what it commits.
- **Security scan:** if the project has one wired up, run it. Show any findings
  with file and line numbers and attempt a fix. Never hand back unresolved
  high-confidence warnings as a pass.
- If a gate does not exist for an app, skip it and say so, naming the app's
  directory and the gate — don't substitute a different tool. A path that no app
  covers gets the same line: a skipped gate otherwise reads exactly like a
  passing one.

## Hand back

Per app: its directory, each gate it ran with its command and result, each gate
skipped or not run and why, and the sources no test mapped to. Then the paths no
app covers, and every file an autofix or a fix here changed. Resolve only, the
commands and their directories instead of results.

# CLAUDE.md project standards

This repository is a Claude Code plugin. Its payload is prompt files —
commands, skills, agents, hooks — and the shell scripts they call.
`GLOSSARY.md` holds the vocabulary, each `plugins/<name>/README.md` its plugin's
surface, `docs/why.md` the reasoning. Read them rather than restating them here.

## Rules

- **Prompt files are prose an agent reads.** They have no specs; don't offer to
  add any.
- **Checks:** run `./scripts/lint.sh`, and `tests/<script>.sh` for each kit
  script — or `scripts/lint.sh` — your change touches, before opening a PR. CI
  (`.github/workflows/lint.yml`) runs all of them again. A behaviour worth
  guarding goes into its script's suite.
- **No version.** Never add `version` to `plugin.json` or the marketplace entry;
  the commit is the version (ADR 0006), and lint fails on one.
- **Kit scripts are named from `${CLAUDE_PLUGIN_ROOT}/agent-scripts/`,** and every
  `<plugin>:` name a prompt still uses — an agent's, or a command a person is
  told to type — must resolve to a piece its own plugin, or one it declares in
  `dependencies`, ships. Lint checks both, and every piece's licence notice.
- **Ask for a skill by its need, not its name.** A prompt that needs another
  skill says what it needs, and the skill's `description` is what selects it. No
  prompt names another skill, and no prompt reads a section of another piece's
  file. A skill's own frontmatter, its plugin's README and the docs, which
  index and explain the pieces, may name it. Agents are the exception: the
  Agent tool launches them by `subagent_type`. So is a command a person is told
  to type, written with its leading `/`. A `description` is therefore an
  interface: it must match its callers' words, and no two may match one
  request. Lint fails a skill's `<plugin>:<name>` in another prompt.
- **Copied-in skills follow [the vendoring convention](docs/companion-skills.md#vendoring).**
  A skill with an `UPSTREAM` sidecar is a fork; `scripts/check-upstream.sh`
  reports upstream drift, and a hand edit diverges it silently.
- **Branch and PR, never `main`.** Branch off a freshly fetched `origin/main`;
  merge on GitHub, not locally.
- **Never name a consuming project** — product, repo, domain terms or paths — in
  anything this repo publishes, commits and PRs included. Write "a consuming
  project", and a placeholder such as `web/` for a path.
- **Worktrees live in `.claude/worktrees/`.** Prune them from recursive searches
  (`find . -path ./.claude/worktrees -prune -o …`, or `rg`).
- **`tmp/`, `tickets/`, `reviews/` and `.claude/worktrees/` are gitignored
  local state.** Never make a prompt file depend on one.

## Writing

- Treat an edit to a skill's or agent's `description` like a renamed
  interface: check its callers' words still reach it, and nothing else now
  matches the same request.
- A fact lives in one place: a prompt file owns its own mechanism, `GLOSSARY.md`
  the vocabulary, `docs/` cross-file invariants and the why, `docs/adr/` a
  decision with a rejected alternative.
- Comment the *why*, never the *what*. Docs state what holds now, not how it came
  to hold; no ticket-number banners.
- Never add a changelog, roadmap or design doc, and never write a memory file:
  workflow knowledge goes in `docs/`.

## Subagent routing

The lead session's own subagents are in `.claude/agents/`: `research`, `builder`
and `reviewer`. They split the work no kit command carries. A kit command that
launches its own agents runs those, not these. The three agents and this
routing are adapted from Brad Bonanno's *Give Fable a team* (FounderOS Field
Guide 01), used with his permission —
[youtube.com/@bradbonanno](https://youtube.com/@bradbonanno).

- Keep the lead session in charge: it plans, assigns work and accepts the
  result. A lead on a model other than Opus or Sonnet runs no worker on its own
  model.
- Use the built-in Explore, launched with `model: sonnet`, for discovery in this
  repository that means reading across several files — a sweep where only the
  conclusion matters. Do a lookup whose target you already know yourself, with
  `rg`.
- Use `claude-code-guide` for Claude Code's own plugin and skill docs, `research`
  for other outside docs and facts, `builder` once the files, approach and done
  criteria are clear, and `reviewer` to check the finished change against the
  original brief. Keep `research`, `builder` and `reviewer` on the model and
  effort their files set.
- Always launch `builder` with `isolation: "worktree"`, so its edits land in a
  fresh worktree under `.claude/worktrees/` and never in the lead's checkout.
  `builder`'s own `isolation: worktree` covers a launch that passes none, but
  not one as a named teammate, which runs in the main checkout unless the call
  itself asks. The lead checks the diff there, hands that path to `reviewer`,
  and commits on the worktree's branch.
- Brief each worker in four parts before launching it:
  - **Goal:** what to do and what finished looks like, including the checks
    above.
  - **Scope:** the relevant files or sources, and what it may change.
  - **Context:** what is already known and what has been tried, so it doesn't
    redo or retry it.
  - **Return:** a short result with its evidence and the checks it ran.

  Workers never commit or push: the lead commits once it has checked the
  worker's diff. The lead's PR body names its ticket: `Closes: #<n>` when the
  PR closes it, `Part of: #<n>` when it does not.
- Send concrete review findings back to `builder`, then recheck.
- Handle small changes directly: a typo, a wording fix, or a change only to
  tests or to this file. Any change to a prompt file or a kit script goes
  through `reviewer` before its PR is opened, and through `builder` when it
  touches more than one file. Every merge reaches every installed session, so a
  one-line change to a skill is never small.


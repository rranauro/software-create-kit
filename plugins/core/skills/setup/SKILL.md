---
name: setup
description: Print a proposed kit configuration for this project — the `CLAUDE.md` sections its installed plugins read, filled from what the repo already states, and `gh label create` lines for the kit labels it lacks — for the owner to paste. Writes nothing.
disable-model-invocation: true
license: MIT — Copyright (c) 2026 Ron Ranauro, https://github.com/rranauro/software-create-kit
---

Draft the kit configuration this project's instructions could carry, and the
labels its repository lacks, and print both. The owner reads them and decides
what goes in.

**Arguments:** `$ARGUMENTS` — none.

Every setting the kit reads has a default, so a project can start with none.
But a default is a guess where the repository already says otherwise — a
tracker it files on, the commands its CI runs, a glossary kept somewhere other
than the root — and each pass that guesses again can guess differently. This
skill reads what the repository states once, and proposes it as the sections
the installed plugins read, so the owner settles them in one sitting.

**Only a person starts this**, by typing it. No model, no handoff and no
scheduled pass runs it: what it proposes are rules every later pass obeys —
the commands a gate runs, the tracker a ticket is filed on — and a pass that
drafted its own would be granting itself them.

**It writes no file and changes nothing in the project or on GitHub.** It
reads, and it prints. It never edits `CLAUDE.md`, `CLAUDE.local.md` or
`AGENTS.md`, never runs `gh label create` or any other GitHub write, and never
runs a gate, a test or a recipe it finds — the owner adds what they want
themselves, because what goes into their instructions and their repository's
vocabulary is theirs to decide.

---

## Step 1 · `survey` — Read what the project has

Work from the main checkout (the first `worktree` line of
`git worktree list --porcelain`), and read — never run — each of these.

### Which plugins are installed

A plugin of this marketplace is installed when the session lists any skill or
agent under its name: `plan`, `build`, `review`, `core`, `land`,
`hygiene` or `rails`. Note each one found. Only an installed plugin's sections
are proposed or reported below; a section no installed plugin reads is noise.

### The project's rules, once

Load, through the Skill tool, the skill that finds what a project's rules say,
and read every rules file it names, once. Take from that one read:

- **Every setting the installed plugins read, stated in any form** — a kit
  section, a `key:` line such as `tickets:` or `glossary:`, or a sentence under
  any heading, as the readers themselves accept it: "Tickets live in Linear
  team ENG" under `## Process` names the tracker as surely as a `## Tickets`
  section does. Note the file it is in and its words as written. A setting
  found is reported as **present**, never proposed again, whatever the
  repository's evidence below would have proposed. Where that evidence differs
  from what the setting says — a gate command CI no longer runs, a glossary
  path that does not exist — say what differs, line by line; the owner decides
  which is right.
- **The project's label mapping**, as that skill's labels rule reads it: each
  role it names its own label for, and each it says it does not use.

### The evidence for each proposal

- **The tracker.** `gh repo view --json nameWithOwner,hasIssuesEnabled`, a
  read. Issues enabled is a basis for a `## Tickets` section naming that
  repository; issues disabled, no GitHub remote, or `gh` unable to reach it is
  none.
- **The gates.** Load, through the Skill tool, the skill that resolves the
  project's own test, lint and security gates, and ask it to resolve only —
  never to run one — handing it every path `git ls-files` lists from the main
  checkout, so it sorts the whole repository into its apps. Note each command,
  the directory it runs from, and where it came from: the rules, a manifest or
  CI. A gate resolved from the rules is already stated, so it is present.
- **The design roles.** Load, through the Skill tool, the skill that resolves
  which skill or agent a project configures for a design role, for the
  section's format and its three roles. For each role, look for a skill or
  agent the session lists whose description answers that role's question. On
  a Rails stack with the `rails` plugin installed, its design skills answer
  all three.
- **The glossary and ADRs.** A glossary file — `GLOSSARY.md`, a legacy root
  `CONTEXT.md`, or one elsewhere such as under `docs/` — and a directory of
  ADRs, such as `docs/adr/` or `docs/decisions/`, wherever they are.
- **The working files.** Whether `tmp/` is tracked (`git ls-files tmp`), and
  whether the rules forbid new entries at the root. Either is a reason for the
  owner to move the kit's temporary directory, though neither says where to.
- **The labels.** `gh label list --limit 500 --json name`, a read.

## Step 2 · `print` — Show the proposal

Print, to the console, in this order. Then stop.

### 1. The installed plugins

One line naming each plugin of this marketplace the session lists.

### 2. The proposed block

A fenced `markdown` block ready to paste, holding only the sections below whose
setting Step 1 did not find stated in any form, and that Step 1 found a basis
for. Each value is the repository's own, never a placeholder: a section with
nothing to fill is left out, and listed under *left as default*.

- **`## Tickets`**, read by `plan` and `build`:
  `tickets: GitHub issues on <owner>/<repo>`, filled from `gh repo view`. Say
  beneath the block that GitHub enables issues on every new repository, so
  the owner should confirm GitHub issues really are where the project tracks
  its work. Left out where issues are disabled or there is no GitHub remote —
  say that tickets then come back as text and nothing is filed.
- **`## Gates`**, read by every pass that runs the project's gates: one line
  each for test, lint and security, the command verbatim, and the directory
  it runs from where that is not the root — one set per app in a monorepo.
  Say beneath the block that a command stated in the rules wins over the
  manifest and CI the gates would otherwise be read from, so stating them
  fixes what every pass runs. A gate resolved from the rules is present, not
  proposed; a gate nothing resolved is left out and named.
- **`## Design skills`**, read by `build`, `hygiene` and `core`: one line per
  role, in the format the design-roles skill gives, naming the skill or agent
  with its namespace. A role nothing in the session answers is left out —
  say that a reader then uses its own judgement on that question.
- **`## Glossary and ADRs`**, read by `plan`: a `glossary:` line for the
  glossary file found and an `adr:` line for the ADR directory found, relative
  to the root, even where they sit at the default locations — naming them is
  what keeps a later pass from looking elsewhere. Neither found → left out,
  with the defaults `GLOSSARY.md` and `docs/adr/`.
- **`## Working files`**, read by `build`, `review`, `hygiene` and `core`:
  never in the block, since the repository states no path for it to carry.
  List it under *left as default*, `tmp/`. Where Step 1 found a reason to
  move it — `tmp/` tracked, or new root entries forbidden — give that reason,
  and say the owner picks the path.

### 3. Already present

Each setting the rules already state, in whatever form: the file it is in, its
words, and what the repository's evidence says differently, if anything.

### 4. Left as default

Every other section an installed plugin reads, each with why it is not
proposed — present, no basis found, or a default that already fits:

- **build:** `## Worktrees`, `## Stopped tickets`.
- **review:** `## Review sources`, `## Review triggers`,
  `## Review output` — a section under its older heading,
  `## Visual PR and review output`, is this one, and present.
- **land:** `## Auto-merge`, `## Hold check`, `## Ship gate`.
- **hygiene:** `## Spec groups`.

And each section from the proposed block that was left out, with the reason
given there.

### 5. Labels

The kit's labels, in their canonical names:

```sh
gh label create kit-hold --description "A person merges this PR, not auto-merge"
gh label create kit-blocked --description "Waiting on something outside the work"
gh label create user-experience --description "Accepted by someone looking at the result"
gh label create ready-for-human --description "For a person to take, not an agent"
gh label create technical-debt --description "Accepted as behaviour preserved"
gh label create improve-codebase --description "Filed by the architecture scan"
gh label create epic --description "The parent the slices were cut from"
```

and `bug` and `enhancement`, which every GitHub repository starts with but an
owner may have deleted.

Check each against `gh label list`, through the project's label mapping,
comparing names case-insensitively — GitHub treats `Bug` and `bug` as one
label, so a create line for either would fail:

- **Mapped to the project's own name** → check that name, and print its
  create line under that name where it is missing.
- **The project says it does not use it** → skip it, and say it was skipped.
- **Otherwise** → check the canonical name.

Print, as one fenced `sh` block, the create line of each label missing, with
its description from the list above, or `gh label create bug` and
`gh label create enhancement` for those two. Print "none missing" where none
is. Where `gh` could not reach the repository, say the labels were not
checked, and print the whole list as the owner's fallback.

Say why the owner runs these and the kit does not: the kit applies a label but
never creates one, since a pass may not invent a repository's vocabulary, and
a pass that finds its label missing says so rather than creating it.

### 6. Worktrees

`## Worktrees` is not drafted here. The plugin that makes worktrees has its own
person-typed command that reads how the project makes a worktree and serves its
app, and prints that section; its README names it.

### 7. How to add it

Paste the block into `CLAUDE.md` at the repository root, or a sub-project's
when a setting is that project's; into `AGENTS.md` for a project whose agents
read that; or into `CLAUDE.local.md` for a setting that is one developer's
own. Which file wins where two carry a section is the project's rules' to say:
the nearer file, and at one level `CLAUDE.local.md` over `CLAUDE.md` over
`AGENTS.md`. Say plainly that this skill wrote nothing and created nothing,
and that the owner adds what they want themselves.

Then stop.

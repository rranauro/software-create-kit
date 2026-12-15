# Worktree layout

A project's worktrees are the project's business. Claude Code makes and wires
them: the kit has it make each one, as `build:make-worktree` says, and the
project's own Claude Code declarations wire it. How they are served and
removed the kit takes from one place: a `## Worktrees` section in the
project's instructions — `CLAUDE.md`, `AGENTS.md` for a project whose
agents read that, or a developer's own `CLAUDE.local.md`. `core:project-rules`
says which wins where two carry it.

**A project that declares nothing gets plain git.** A ticket's worktree lands
under `.claude/worktrees/` holding only tracked files, on a branch checked out
from `origin/<base>`; no server boots, and reclaim removes it with
`git worktree remove`. The kit never guesses a convention from a `justfile`
recipe or a `make` target: a guess re-made by every pass is a rule nobody
wrote, and one that can differ from pass to pass.

## Drafting the section

Run `/build:setup-worktrees` in the project. It reads what the project has —
worktree recipes, a dev-server command, the gitignored files the app needs to
boot, dependency directories — and prints a proposed `## Worktrees` section,
what each line means, and where to paste it, with the Claude Code declarations
below drafted beside it. It writes no file: what goes into the project's
instructions and settings is the owner's to decide. Only a person can start
it; no model and no scheduled pass can, since what it proposes are commands the
kit will run on the project's behalf.

The section's format lives in `build:worktree-server`, a skill no person
invokes; the kit's prompts load it — its *The lines* says what every line
means and how a command line is called.

## Delegating to your project's own command

If your project already owns this — a `just` recipe, a `make` target, a setup
script that creates the worktree *and* installs deps and links a dev proxy —
run it from a WorktreeCreate hook in `.claude/settings.json`. Claude Code calls
the hook in place of its own `git worktree add`, and the hook prints the new
worktree's absolute path as the last line of its stdout. The kit takes the
path from inside the worktree Claude Code hands it rather than assuming one, so
a layout this suite has never seen still works. A hook replaces `.worktreeinclude` handling, so it copies the gitignored
files it needs itself.

Declare its teardown in `## Worktrees`:

```markdown
## Worktrees
- remove: `just del-worktree <branch>`
```

Declaring `remove` matters more than it looks. A recipe that unlinks a dev proxy
or drops a registered subdomain is doing something no generic
`git worktree remove` can reconstruct, and skipping it leaks that resource on
every cleanup.

The `remove` line is the call: the example above receives the branch alone, and
one written with `<path>` receives the path. Its non-zero exit leaves the
worktree and its branch where they are, since the project's teardown is checking
something the kit cannot see — `build:worktree-reclaim` `layout` says more.

## Linking what a fresh worktree lacks

A fresh worktree holds only tracked files. Whatever gitignored file the app
needs at boot — encrypted credentials and their key, a `.env`, installed
dependencies — is missing, and the failures that causes are indirect: blank
config, a boot-time abort, `command not found` from a test runner that is not
on disk. Which files those are is the project's to say, in Claude Code's own
declarations:

- **`.worktreeinclude`** at the repository root, in gitignore syntax: a file
  that matches it *and* is gitignored is copied into each new worktree.
  Both halves of encrypted credentials — the ciphertext is useless without its
  key.
- **`worktree.symlinkDirectories`** in `.claude/settings.json`: directories,
  such as `node_modules`, symlinked from the main checkout rather than copied
  or reinstalled.

With neither, the worktree has what git gave it. Where Claude Code's own tool
is unavailable — a subagent with a cwd override, a session already in a
worktree — the kit's `worktree-make.sh` makes the worktree and applies the same
declarations, or runs the same WorktreeCreate hook, itself. What it cannot
apply — a declared directory the main checkout lacks, settings it has no `jq`
to read, or a hook only Claude Code can run: one of another type than
`command`, or any WorktreeCreate hook in managed policy or an installed
plugin's hooks — leaves the worktree unwired, and the kit says so before
anything builds there. It honours `disableAllHooks`. Claude Code's own
permission approvals need nothing: it shares them across a repository's
worktrees.

## A server per worktree

A project can declare how its app boots in a worktree and where it answers:

```markdown
## Worktrees
- remove: `just del-worktree <branch>`
- server: `bin/dev`
- url: `http://<branch>.localhost`
- stop: `bin/dev-stop <path>`
```

Declare `remove` too, and make it stop the server: it is the only teardown the
kit runs for a worktree, so a project without one gets no server at all. A
project declaring no `server` boots nothing.

Where the address is computed rather than written down — a port derived from
the ticket number, say — declare `url-command` in place of `url`: a command of
your own, called as `server` is, from inside the worktree, that prints the
address on its first line:

```markdown
## Worktrees
- remove: `just del-worktree <branch>`
- server: `bin/dev`
- url-command: `bin/worktree-url <branch>`
- stop: `bin/dev-stop <path>`
```

The kit still derives no port or hostname: the address is what your command
prints. Declare one or the other — where both are there, `url` wins.

A pass boots the server only for the step that needs it — a screenshot, a
review's probe, a walk — and stops it when that step is done, so it needs
`stop`: a line that stops the server and leaves the worktree standing. Where a
person walks the running app, the server lives as long as the walk. Without
`stop`, nothing that needs the server runs. `build:worktree-server` *The
worktree's server* says when and how.

## Who reclaims a worktree

**Only a person.** Nothing native removes a worktree when its PR merges, and
the kit adds nothing that does: a project can have its own policy, a person
their own worktrees, and Claude Code its own in the same `.claude/worktrees/`
directory, and nothing outside a worktree can tell a ticket in flight from one
stopped or abandoned. So `/build:worktree-reclaim` reclaims the worktree a person
names — by branch, path or PR number — or sweeps them all and shows the person
a verdict for each before acting on the ones they confirm.
`docs/adr/0020-a-ticket-is-led-to-its-pr-and-a-person-reclaims.md` says why.

**A `git worktree lock` holds either way**, however old: it is a person saying
they are in there. Uncommitted work holds a worktree too.

A worktree outside `.claude/worktrees/` — where a WorktreeCreate hook put it —
also narrows what a confirmed sweep will clear as husks. Under the default
layout `.claude/worktrees/` holds nothing but worktrees — the kit's, and Claude
Code's own — so anything git no longer names is a husk, and a sweep the person
confirms clears it. Under a sibling layout like `../<repo>-<branch>`, the same
diff would propose deleting unrelated repositories that happen to share the
parent — so the sweep falls back to sweeping only paths it removed in that run,
and says so.

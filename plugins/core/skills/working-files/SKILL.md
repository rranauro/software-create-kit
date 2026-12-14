---
name: working-files
description: Resolve where the kit keeps a project's working files — the temporary directory and the review output — from the project's `## Working files` and `## Review output` sections, and keep one inside the repository out of git without touching a tracked `.gitignore`. Use whenever a command or skill builds one of those paths, before it reads, writes or excludes it.
license: MIT — Copyright (c) 2026 Ron Ranauro, https://github.com/rranauro/software-create-kit
---

# Working Files

The places the kit reads and writes sit at the repository root by default. A
monorepo that forbids new root entries has to be able to move them, and every
reader has to agree on where they went — a report written to one directory and
looked for in another is a report nobody finds. So no command or skill
builds one of these paths itself. It asks here.

**This is shared mechanism, not an entry point.** It owns the section's keys and
the exclude rule; what lives in each location belongs to whoever writes it.

## The section

Look for a `## Working files` section in the project's rules — load, through the Skill tool, the skill that
finds what a project's rules say:

```markdown
## Working files
- tmp: `tools/kit/tmp`
```

| Key | What lives there | Default |
|---|---|---|
| `tmp` | Temporary pages and reports, such as the architecture scan's report | `tmp/` |
| review output | The pages the review of a pull request writes, per PR | `tmp/reviews/pr-<n>/` |

**The review output is declared elsewhere** — as the `Location:` line of the
project's `## Review output` section, or of one under its older heading
`## Visual PR and review output`, read the same — and resolved here like any
other key, so a project that never declared it gets a location and no question.
`<n>` is the caller's to fill.

**Every key is optional.** An absent key is its default, and so is every key when
the section is absent — a project that names nothing sees the toplevel layout it
always had.

**The glossary and the ADR directory are not working files.** They are
repository content, found where the project's domain model says they live.

**A `plans` or `tickets` key is no longer read.** A project that still declares
one runs every command as if it were absent; ignore it without error or warning.

**A path is relative to the repository root, whichever file declared it.** A
sub-project's `CLAUDE.md` writing `tmp: web/tmp` means the same directory
the toplevel one would, so a line copied between files cannot silently move.
**A path may also be absolute**, meaning outside the repository —
that belongs in `CLAUDE.local.md`, since no other developer has that directory.

## What a caller gets back

**One absolute path per key**, so no caller picks its own base directory. A
relative path is joined to the main checkout the project's rules were read
from — never a worktree, where a file dies with the ticket. An absolute path
is returned as written. Say with each one whether it is inside the repository.

**Resolve every key once per pass, from the single rules read, and reuse them.**
A caller that already holds `<tmp>` from earlier in the pass uses it rather
than asking again.

**A location is ready to write the moment it is resolved.** On its first
resolution in a pass, create it and, if it is inside the repository, keep it
out of git, in one call:

```
${CLAUDE_PLUGIN_ROOT}/agent-scripts/local-files.sh ready <main checkout> <path>
```

The exclude it writes is the main checkout's `info/exclude`, in the common git
directory every worktree reads. It is a script because each part — the
directory, the appended line, the lookup of where the exclude lives — written
out as commands is a redirect or a nested lookup a session's allow rules do not
match, where the script is one call they can name. The review output is the
exception on both counts: it is made ready only when one of its writers asks for
it, so a pass that writes no page leaves no directory, and what is excluded is
the directory above the `<n>` component — passed as `<path>`, one exclude for
every PR — leaving the per-PR directory to the writer. A declared location with
no `<n>` is excluded whole. So no writer creates, excludes or defaults a
location itself, and whichever writer touches it first, it is handled the same
way.

**Never edit a tracked `.gitignore` to do it.** These writes run from the main
checkout, usually on the default branch, so an added line is a tracked change no
ticket owns — it ships with whoever's PR picks it up next, or with nobody's.
`info/exclude` under the common directory is per-clone and covers every worktree
of it. A project that wants the entry tracked lands it in a PR of its own.

## Never

- Move files already at an old location when the section changes. The project
  moves them, or leaves them.

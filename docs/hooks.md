# Hooks

The kit registers no hook.

## Why a commit gate is a hook and not a command

A gate is binary — did it pass? — and a hook can't be talked out of it the way a
command can when the code looks fine. Remediation is the opposite: triaging a
security scanner's finding into a real hole or a false positive is judgment, and
a shell script has none. So a project's hook enforces and `core:project-gates`
fixes, which keeps the kit stack-neutral. Tests stay in the skill for the same
reason — choosing which tests cover a change is judgment, and a full suite would
blow the hook timeout. Every kit prompt that commits runs the skill first, and
the hook still has the last word on the commit itself.

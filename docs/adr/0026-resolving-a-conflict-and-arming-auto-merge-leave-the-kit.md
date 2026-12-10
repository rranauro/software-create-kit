# Resolving a conflict and arming auto-merge leave the kit

Resolving a PR's merge conflict and arming its auto-merge are part of landing
one's own PR, like answering its review comments, not part of planning,
building or reviewing. So both leave the kit for the plugin ADR 0025 created,
named `land` for what its three skills share: the author's last stretch on
their own PR. It still declares no dependencies and names nothing in the kit.

`/land:resolve-conflict` is person-run and runs on Sonnet: its job is
mechanical. It brings the base in by a merge commit — never a rebase, never a
forced push, since a rebase of a pushed branch rewrites its commits and can
only be pushed by force, overwriting whatever a peer, a bot or a review pass
pushed meanwhile. It resolves only mechanical conflicts, checks the conflicted
files with the tests the project's instructions say cover them, and pushes.
Where the sides disagree about behavior, or the check fails, it aborts, pushes
nothing, and comments on the PR itself. It finds its own worktree, reads the
project's instructions directly, and waits for no review round.

The auto-merge rule becomes a skill a person asks for, and keeps its rules:
`## Auto-merge` `- off` or a repository that disallows auto-merge means no,
`- method:` sets the merge method, and a PR carrying `kit-hold` is not armed —
and is disarmed — unless `## Hold check` says `- required`. `kit-hold` keeps
its meaning; `/build:new-pull-request` still carries it onto a PR.

The kit no longer runs a ship gate. `## Ship gate` is read by
`/land:resolve-conflict` alone, once on the head it pushed and only while
that head is still the PR's; without one, CI is the gate.

`land` stays portable, since `respond` and the auto-merge skill install
through the Agent Skills CLI. `resolve-conflict` carries `model:` and
`disable-model-invocation:`, which are no Agent Skills keys, so the lint exempts
exactly that skill from the spec-key check, and the README installs only the
other two outside Claude Code.

This supersedes ADR 0010.

## Considered Options

**Retire auto-merge.** Its only callers were the review round and
resolve-conflict, so the move leaves it with none. Rejected: arming a PR is
still something a person wants done by rule, with a hold respected, and the
rule is worth keeping in one place a person can call.

**Keep resolve-conflict in the kit, or in a plugin that depends on it.**
Rejected: it leaned on the kit's worktree, stop, gates and auto-merge skills
and on the review round, for a job that needs none of them. A plugin carrying
those dependencies installs only beside the kit and moves with every kit
change, as ADR 0025 found for the round.

**Run it automatically.** A check shortly after a PR opens, repeated a bounded
number of times, would catch a conflict before anyone notices. Parked, not
rejected: it stays person-run until the owner comes back to it.

## Consequences

A conflicted PR is unstuck the same way whether or not the kit is installed,
and the merge it pushes is one commit a squash merge folds away.

Nothing in the kit arms, disarms or merges a PR, and nothing in it runs a
project's full suite.

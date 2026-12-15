# Editing the kit

This page covers when an edit to the kit takes effect in an open session, the
rules for a prompt file's `description` and its model pins, and why an agent
the build plugin's ticket lead launches never ends a turn with its own work
still running.

Half of what this plugin ships is read once, when the session starts. The other
half is read every time it runs. Editing across that line is the difference
between a change that takes effect and one that will not until you restart, and
nothing in the checkout looks different either way.

| Payload | When it is read | An edit takes effect |
|---|---|---|
| `plugins/*/skills/*/SKILL.md` and its bundled files | Session start | After a restart |
| `plugins/build/agents/*.md` | Session start | After a restart |
| `plugins/*/{agent-scripts,lib}/*.sh` | Every run, by path | Immediately |

The scripts are on the immediate side because nothing
loads their contents at session start — a skill names one by path,
`${CLAUDE_PLUGIN_ROOT}/agent-scripts/base-show.sh`, and the shell reads the file on
disk when it runs. The prose deciding *whether* to run
it was fixed at session start; the file it runs is whatever you last saved.

## A command edited here keeps running until you restart

This checkout resolves the plugin from its own tree, so the file you edit is the
file the plugin ships. That is what makes the stale version hard to see: the
path is right, the content is right, `git log` is right, and the behavior is the
one from before you started.

It bites hardest in this repo, because `CLAUDE.md` requires the workflow to be
changed through the workflow. You ship a change to `build:start-ticket`, invoke it
to watch the change work, and get the version from session start. Merging the PR
does not help. Pulling does not help. **Restart the session** — that is the only
thing that picks a command or skill body up.

## A skill body you are quoting may be a snapshot

The loud half of this is a command that behaves wrong, and you at least see
something. The quiet half is worse: an injected skill body reads exactly like
the file, with no marker saying which it is. A fact read out of one mid-session
can be stale while reading as authoritative — a step that has since been
rewritten, a command it names that has since been deleted — and nothing about
the reading feels uncertain. What comes out of that is a bug filed against a
file that is already correct.

So the question before quoting a command or skill as evidence is not *have I
read this?* but **am I reading the file, or a snapshot?** Where the answer
matters — filing a bug against a prompt file, asserting what a command does now,
checking whether an edit landed — read the file with `cat` and quote that. A
targeted read costs nothing, and it is the only thing that tells the two apart.

"Restart to be safe" is the wrong lesson, and the reason the table is here:
most of what you touch on a given day sits on one side of the line or the other,
and knowing which is cheaper than restarting on every edit.

## A command another prompt hands off to needs a `description`

Claude Code merges commands into the same listing as skills, but a command with
no `description:` in its frontmatter is absent from that listing — and the Skill
tool accepts only names the listing carries. So a prompt telling the agent to
invoke an undescribed command produces a refusal and a hand-back asking the user
to run it themselves, which is the whole handoff lost. Nothing fails loudly: the
call site reads fine and the refusal comes at run time, with nobody watching — so
give the command a description in the same change as the handoff.

Reading the command file by path is not the fallback it looks like. `$ARGUMENTS`
stays unsubstituted and the frontmatter is ignored, so the agent imitates the
command instead of running it. A handoff reaches its target through the Skill
tool, which the agent is told to load by the need it states — "load, through the
Skill tool, the skill that …" — and which the target's `description` answers,
or it does not reach it at all. The name lives only in the target's frontmatter
and its plugin's README (`CLAUDE.md` has the rule).

**The test is per call site, not a fixed list.** A command needs a description
when some prompt tells the agent to invoke it, and no command is one today:
`build:new-pull-request`, the kit's handoff target, is a skill, which carries a
description in any case. Adding a handoff is what adds a target,
so check the one you are writing rather than trusting this sentence to still be
exhaustive.

**Naming a command is not handing off to it.** A prompt that offers the user a
command, or cites one to say where a boundary falls, needs nothing from the
listing — the slash form is the right spelling there, because a person is who
reads it. Only an imperative aimed at the agent is a handoff.

A command nothing hands off to has no `description`, deliberately. Those are
entry points a person invokes by name, and an entry point that self-starts is the
failure the omission prevents. It is also why each description's "Use when"
states the narrow need its callers hand off, never its broad topic: being listed
is what would otherwise let the model reach for the skill on a subject nobody
handed it — a person asking in conversation to address review comments must not
start a round that pushes and arms auto-merge.
`/plan:architect` is the described exception: it is an Agent Skill, which
the spec requires to carry a description, and `disable-model-invocation` is no
spec key, so its "Use when" names an explicit ask rather than a topic.

`disable-model-invocation: true` would guarantee no command self-starts, but it
also blocks a scheduled task whose prompt *is* the command, so staying
unlisted is the weaker tool that costs nothing.

`/build:setup-worktrees` is a skill that carries it, for exactly that reason. What
it drafts are commands the kit will run on the project's behalf, so no model,
handoff or scheduled pass should ever start it: only a person typing it.
Blocking a scheduled task is the point there, not a cost — and with the model
unable to invoke it, its `description` can describe the skill without letting
the model reach for it.

## A build agent waits on its own work before its turn ends

Every agent the build plugin's ticket lead launches — `designer`,
`implementer`, `shape-reviewer` and `verifier` — runs its commands in the
foreground and lets them finish, a long gate on Bash's longest timeout; it never
ends a turn with one still running in the background. The Agent tool reports a
child that is waiting on its own background work as finished, and hands its
lead whatever interim text it has as the result. A lead with a person behind it
only reads a wrong report. A lead that is itself a subagent, as under an epic
run, then has no live work left, and Claude Code forces it to hand back at once:
the child's real report arrives after its caller has ended, and the run stops at
that step with its work built but never opened as a PR.

So a command that outlasts the timeout is reported as timed out, a result like
any other, and never left running; one Bash moved to the background itself is
stopped by its task id first. Each of those four agents' Output paragraphs
carries the rule, in the same words, so a new agent the ticket lead launches
copies it with the rest of that paragraph.

## Only work that starts its own turn names a model

A `model:` or `effort:` in a prompt file's frontmatter does not stay with that
file. It applies for the rest of the current turn, so it lands on whatever runs
after it in the same turn — the caller included. A cheap model pinned on
`build:new-pull-request` would carry the rest of its caller's turn after the PR
opened, and an effort pinned on an axis skill would drag down the pass that
consulted it.

So the override belongs only where the turn it governs is the file's own:

| Prompt file | May name a model or effort |
|---|---|
| A plugin subagent | Yes — it runs isolated, and its turn ends when it hands back. |
| A skill with `context: fork` | Yes — the same isolation. |
| A command a person invokes, or a skill with `disable-model-invocation: true` | Yes — only a person's invocation starts it, and that starts its turn. |
| Any other skill that runs inline | No — run it isolated instead, as either of the first two. |
| A command another prompt hands off to | No — the Skill tool runs it inside its caller's turn, which makes it inline. |

**A subagent's pin is a default, not a lock.** Claude Code runs a subagent on
the first of these that names a model: a model passed on the Agent call, then
the `model` in the agent's own frontmatter, then the
`CLAUDE_CODE_SUBAGENT_MODEL` environment variable, then the model of the session
that launched it. A frontmatter `model: inherit` counts as naming one — the
launching session's — and outranks the variable. So a prompt that launches a
pinned subagent passes no model — the pin is the kit's choice, and a model
written into the call puts whatever the caller happened to run in its place.

The operator's lever sits outside that order. With
`CLAUDE_CODE_SUBAGENT_MODEL_FORCE` set to `1`, Claude Code ignores every agent's
`model` field and refuses a model on the call, and runs each subagent on
`CLAUDE_CODE_SUBAGENT_MODEL`. The variable set alone reaches only an agent that
pins nothing.

`scripts/lint.sh` fails on the fourth row and names the file. It does not hold
the fifth: no command carries a `description` today, so the row is this
section's to carry when a handoff is added.

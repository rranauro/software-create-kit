#!/usr/bin/env bash
# Make a worktree and wire it as the project declares, where Claude Code's own
# EnterWorktree cannot: from a subagent with a cwd override, from inside another
# worktree, or where a setting blocks it. Prints one tab-separated record and
# never prompts. It makes and wires only; the caller runs its checkout in the
# path it prints. build:make-worktree says when a pass runs it.
#
#   worktree-make.sh --name NAME [--session-id ID] [--transcript PATH]
#
# The trap is a worktree that looks ready and is not: one made with a bare
# `git worktree add` holds only tracked files, so a gate that needs a gitignored
# credential or an installed dependency fails on code the ticket never touched.
# So this does what EnterWorktree would have done, and where it cannot, says so
# in the record the caller reads before anything builds there.
#
# Everything is read from, and made under, the main checkout — the first entry
# of `git worktree list` — never the caller's directory: a fallback often runs
# from inside another worktree, and a path taken from there would nest.
#
# The wiring is Claude Code's own declarations, read as it reads them:
#   - a WorktreeCreate hook in `.claude/settings.local.json`,
#     `.claude/settings.json` or `~/.claude/settings.json`, the first command
#     hook in that order. It replaces git, so neither declaration below applies
#     under it. It runs from the main checkout with CLAUDE_PROJECT_DIR set there
#     and Claude Code's input on stdin — session_id, transcript_path (empty
#     unless passed), cwd, hook_event_name, name — and the last non-empty line
#     it prints is the worktree's path. `disableAllHooks: true` in any of the
#     three files means no hook runs, as in Claude Code.
#   - with no hook, `git worktree add --detach` at `.claude/worktrees/NAME`,
#     then each `worktree.symlinkDirectories` entry, merged from the same three
#     files, linked to the main checkout's directory, then every file
#     `.worktreeinclude` (gitignore syntax, at the main checkout's root) matches
#     *and* git ignores, copied to the same relative path — except under a
#     directory just linked, which already holds it.
#
# Some hooks need Claude Code itself: one of another type (http, mcp_tool), and
# any WorktreeCreate hook in managed policy (the files WORKTREE_MAKE_MANAGED
# lists, colon-separated, defaulting to the two system managed-settings.json
# paths) or in a plugin's hooks/hooks.json under ~/.claude/plugins. Those are
# never run here, only found: the worktree is made, and reported unwired naming
# the hook. Where Claude Code would have run such a hook in place of git,
# neither declaration is applied, since the hook would have replaced them. A
# cached plugin that is not enabled still counts — a false unwired costs a look,
# a missed hook costs a failing gate.
#
# Settings files exist but no `jq` to read them is wiring that cannot be known,
# so the worktree is reported unwired rather than plain: a silent plain
# worktree is the very trap above.
#
# Records, and exit codes:
#   wired<TAB>path             0  wiring declared, and all of it applied
#   plain<TAB>path             0  the project declares no wiring
#   unwired<TAB>path<TAB>reason 3 made, but some declared wiring was not applied
#   failed<TAB>reason          4  no worktree made
#   (usage on stderr)          2
set -uo pipefail

name="" session_id="" transcript=""
usage() { echo "worktree-make: $1" >&2; echo "usage: worktree-make.sh --name NAME [--session-id ID] [--transcript PATH]" >&2; exit 2; }

while [ $# -gt 0 ]; do
  case "$1" in
    --name)       [ $# -ge 2 ] || usage "--name needs a value"; name="$2"; shift 2 ;;
    --session-id) [ $# -ge 2 ] || usage "--session-id needs a value"; session_id="$2"; shift 2 ;;
    --transcript) [ $# -ge 2 ] || usage "--transcript needs a value"; transcript="$2"; shift 2 ;;
    *) usage "unknown argument: $1" ;;
  esac
done
[ -n "$name" ] || usage "--name is required"

failed() { printf 'failed\t%s\n' "$1"; exit 4; }

main="$(git worktree list --porcelain 2>/dev/null | sed -n '1s/^worktree //p')"
[ -n "$main" ] && [ -d "$main" ] || failed "not inside a git repository"

settings=""
for f in "$main/.claude/settings.local.json" "$main/.claude/settings.json" "$HOME/.claude/settings.json"; do
  [ -f "$f" ] && settings="$settings$f"$'\n'
done

reasons=""
unwired() { reasons="${reasons:+$reasons; }$1"; }

have_jq=1
command -v jq >/dev/null 2>&1 || have_jq=""

hook="" hook_file="" other_hook="" links="" disabled=""
if [ -n "$settings" ] && [ -z "$have_jq" ]; then
  unwired "jq is not installed, so the WorktreeCreate hook and worktree.symlinkDirectories in the project's settings could not be read"
elif [ -n "$settings" ]; then
  while IFS= read -r f; do
    [ -n "$f" ] || continue
    if ! jq -e . "$f" >/dev/null 2>&1; then
      unwired "${f} is not valid JSON, so its worktree wiring could not be read"
      continue
    fi
    [ "$(jq -r '.disableAllHooks == true' "$f")" = true ] && disabled=1
    if [ -z "$hook" ]; then
      hook="$(jq -r 'first(.hooks.WorktreeCreate[]?.hooks[]? | select(.type == "command") | .command) // empty' "$f")"
      [ -z "$hook" ] || hook_file="$f"
    fi
    [ -n "$other_hook" ] || other_hook="$(jq -r 'first(.hooks.WorktreeCreate[]?.hooks[]? | select(.type != "command") | .type) // empty' "$f" | sed "s|.\$|& in ${f}|")"
    links="$links$(jq -r '.worktree.symlinkDirectories[]? // empty' "$f")"$'\n'
  done <<< "$settings"
fi
[ -z "$disabled" ] || { hook=""; other_hook=""; }

# Hooks only Claude Code can run, found by name alone so no jq is needed:
# managed policy's, which disableAllHooks outside it does not reach, and every
# plugin's.
unseen=""
managed="${WORKTREE_MAKE_MANAGED-/Library/Application Support/ClaudeCode/managed-settings.json:/etc/claude-code/managed-settings.json}"
plugin_hooks=""
[ -n "$disabled" ] || plugin_hooks="$(find "$HOME/.claude/plugins" -path '*/hooks/hooks.json' -type f 2>/dev/null)"
while IFS= read -r f; do
  [ -n "$f" ] && [ -f "$f" ] || continue
  grep -q '"WorktreeCreate"' "$f" 2>/dev/null && unseen="${unseen:+$unseen, }$f"
done < <(printf '%s' "$managed" | tr ':' '\n'; printf '\n%s\n' "$plugin_hooks")
[ -z "$unseen" ] || unwired "a WorktreeCreate hook in ${unseen} only Claude Code can run, so it was not run"

if [ -n "$hook" ]; then
  input="$(jq -nc --arg s "$session_id" --arg t "$transcript" --arg c "$main" --arg n "$name" \
    '{session_id: $s, transcript_path: $t, cwd: $c, hook_event_name: "WorktreeCreate", name: $n}')"
  printed="$(cd "$main" && printf '%s' "$input" | CLAUDE_PROJECT_DIR="$main" bash -c "$hook")"
  code=$?
  [ "$code" -eq 0 ] || failed "the WorktreeCreate hook in $hook_file exited $code"
  path="$(printf '%s\n' "$printed" | sed $'s/\x1b\\[[0-9;?]*[A-Za-z]//g' |
    awk '{ gsub(/^[ \t\r]+|[ \t\r]+$/, "") } length { last = $0 } END { print last }')"
  [ -n "$path" ] || failed "the WorktreeCreate hook in $hook_file printed no path"
  case "$path" in /*) ;; *) path="$main/$path" ;; esac
  [ -d "$path" ] || failed "the WorktreeCreate hook in $hook_file printed $path, which is not a directory"
  path="$(cd "$path" && pwd)"
  if [ -n "$reasons" ]; then printf 'unwired\t%s\t%s\n' "$path" "$reasons"; exit 3; fi
  printf 'wired\t%s\n' "$path"
  exit 0
fi

wt="$main/.claude/worktrees/$name"
[ ! -e "$wt" ] || failed "$wt already exists"
mkdir -p "$(dirname "$wt")" || failed "could not create $(dirname "$wt")"
if ! out="$(git -C "$main" worktree add -q --detach "$wt" 2>&1)"; then
  failed "git worktree add failed: $(printf '%s' "$out" | tr '\n' ' ')"
fi

declared=""
if [ -n "$other_hook" ]; then
  declared=1
  unwired "the WorktreeCreate hook is type ${other_hook}, which only Claude Code can run, so the worktree was made with plain git"
fi

# Neither declaration applies where a hook would have run in place of git: the
# hook would have replaced them, and running them without it is wiring no
# session would get.
replaced=""
[ -z "$other_hook" ] && [ -z "$unseen" ] || replaced=1

linked=""
if [ -z "$replaced" ]; then
  while IFS= read -r d; do
    [ -n "$d" ] || continue
    declared=1
    d="${d%/}"
    if [ ! -d "$main/$d" ]; then
      unwired "worktree.symlinkDirectories lists $d, which the main checkout does not have"
    elif [ -e "$wt/$d" ] || [ -L "$wt/$d" ]; then
      unwired "worktree.symlinkDirectories lists $d, which the worktree already has"
    elif ! { mkdir -p "$(dirname "$wt/$d")" && ln -s "$main/$d" "$wt/$d"; }; then
      unwired "could not link $d from the main checkout"
    else
      linked="$linked$d"$'\n'
    fi
  done < <(printf '%s' "$links" | awk 'length && !seen[$0]++')
fi

under_linked() { # path -> 0 where a directory linked above already holds it
  local d
  while IFS= read -r d; do
    [ -n "$d" ] || continue
    case "$1" in "$d"/*) return 0 ;; esac
  done <<< "$linked"
  return 1
}

if [ -z "$replaced" ] && [ -f "$main/.worktreeinclude" ]; then
  declared=1
  # Untracked files the include file matches, kept only where git also ignores
  # them — the half Claude Code copies. Paths under .claude/worktrees are other
  # worktrees, never the main checkout's own files.
  while IFS= read -r -d '' f; do
    case "$f" in */|.claude/worktrees/*) continue ;; esac
    under_linked "$f" && continue
    mkdir -p "$(dirname "$wt/$f")" && cp -p "$main/$f" "$wt/$f" ||
      unwired "could not copy $f from the main checkout"
  done < <(git -C "$main" ls-files -z --others --ignored --exclude-from=.worktreeinclude |
           git -C "$main" check-ignore -z --stdin)
fi

if [ -n "$reasons" ]; then printf 'unwired\t%s\t%s\n' "$wt" "$reasons"; exit 3; fi
[ -n "$declared" ] && { printf 'wired\t%s\n' "$wt"; exit 0; }
printf 'plain\t%s\n' "$wt"
exit 0

#!/usr/bin/env bash
set -uo pipefail

# The lint checks that guard against a regression nothing else would notice: a
# check that stops failing passes the tree just as a fixed one does. Each case
# runs lint over a copy of this tree with one line added to one prompt file, so
# the tree itself is never touched and a failure is the added line's.

ROOT="$(cd "$(dirname "$0")/.." && pwd)"

passed=0
failed=0
ok()  { echo "  ok   $1"; passed=$((passed + 1)); }
bad() { echo "  FAIL $1" >&2; failed=$((failed + 1)); }

COPY="$(cd "$(mktemp -d)" && pwd -P)"
trap 'rm -rf "$COPY"' EXIT
# Tracked and untracked files alike, less any tracked path already deleted.
(cd "$ROOT" && git ls-files -co --exclude-standard -z |
  while IFS= read -r -d '' f; do [ -e "$f" ] && printf '%s\0' "$f"; done |
  tar --null -T - -cf -) | tar -xf - -C "$COPY"

lint() { (cd "$COPY" && ./scripts/lint.sh >/dev/null 2>&1); }

with_line() { # prompt-file line -> exit status of lint with that line appended
  local f="$COPY/$1" keep rc
  keep="$(mktemp)"
  cp "$f" "$keep"
  printf '\n%s\n' "$2" >>"$f"
  lint
  rc=$?
  cp "$keep" "$f"
  rm -f "$keep"
  return "$rc"
}

echo "==> lint passes on the tree"

if lint; then
  ok "scripts/lint.sh passes on the tree as it stands"
else
  bad "scripts/lint.sh passes on the tree as it stands"
  (cd "$COPY" && ./scripts/lint.sh 2>&1 | grep -E 'FAIL' | head -10 | sed 's/^/       /' >&2)
fi

echo "==> a prompt file names a kit script only from \${CLAUDE_PLUGIN_ROOT}/agent-scripts/"

PROMPT=plugins/core/skills/project-rules/SKILL.md
NAME=base-show.sh

run_line() { printf 'Then run `%s 123` and wait for it.' "$1"; }

if with_line "$PROMPT" "$(run_line "\${CLAUDE_PLUGIN_ROOT}/agent-scripts/$NAME")"; then
  ok "running \${CLAUDE_PLUGIN_ROOT}/agent-scripts/$NAME passes"
else
  bad "running \${CLAUDE_PLUGIN_ROOT}/agent-scripts/$NAME passes"
fi

for path in \
  "\${CLAUDE_PLUGIN_ROOT}/scripts/$NAME" \
  "plugins/core/agent-scripts/$NAME" \
  "scripts/$NAME" \
  "/opt/software-create-kit/plugins/core/agent-scripts/$NAME"; do
  if with_line "$PROMPT" "$(run_line "$path")"; then
    bad "running $path fails lint"
  else
    ok "running $path fails lint"
  fi
done

echo "==> a kit script two plugins ship is the same bytes in each"

SHARED=agent-scripts/base-show.sh

if lint && cmp -s "$COPY/plugins/core/$SHARED" "$COPY/plugins/build/$SHARED" \
  && cmp -s "$COPY/plugins/core/$SHARED" "$COPY/plugins/review/$SHARED"; then
  ok "identical copies of $SHARED in core, build and review pass"
else
  bad "identical copies of $SHARED in core, build and review pass"
fi

if with_line "plugins/review/$SHARED" '# a comment only this copy carries'; then
  bad "a third copy of $SHARED that differs from the first fails lint"
else
  ok "a third copy of $SHARED that differs from the first fails lint"
fi

if with_line "plugins/build/$SHARED" '# a comment only this copy carries'; then
  bad "a copy of $SHARED that differs from the other fails lint"
else
  ok "a copy of $SHARED that differs from the other fails lint"
fi

echo "==> only a skill that starts its own turn names a model"

with_frontmatter() { # prompt-file key-line -> exit status of lint with it in the frontmatter
  local f="$COPY/$1" keep rc
  keep="$(mktemp)"
  cp "$f" "$keep"
  awk -v line="$2" 'NR==1{print; print line; next} {print}' "$keep" >"$f"
  lint
  rc=$?
  cp "$keep" "$f"
  rm -f "$keep"
  return "$rc"
}

if with_frontmatter plugins/build/skills/setup-worktrees/SKILL.md "model: opus"; then
  ok "a person-only inline skill naming a model passes"
else
  bad "a person-only inline skill naming a model passes"
fi

if with_frontmatter plugins/build/skills/worktree-reclaim/SKILL.md "model: opus"; then
  bad "a model-invocable inline skill naming a model fails lint"
else
  ok "a model-invocable inline skill naming a model fails lint"
fi

echo "==> a piece names the kit's repository in its license: line"

# The added line comes first, and the first license: line is the one read.
if with_frontmatter plugins/build/agents/verifier.md "license: MIT — Copyright (c) 2026 Ron Ranauro, https://github.com/rranauro/other-kit"; then
  bad "a piece naming any other repository in its license: line fails lint"
else
  ok "a piece naming any other repository in its license: line fails lint"
fi

echo "==> a portable skill carries only Agent Skills keys, bar the one exemption"

if lint; then
  ok "the exempt pr-upkeep/resolve-conflict, with model: and disable-model-invocation:, passes"
else
  bad "the exempt pr-upkeep/resolve-conflict, with model: and disable-model-invocation:, passes"
fi

# Person-only, so the model check passes it and only the key check can fail it.
if with_frontmatter plugins/pr-upkeep/skills/auto-merge/SKILL.md "disable-model-invocation: true"; then
  bad "a non-exempt portable skill carrying a Claude Code key fails lint"
else
  ok "a non-exempt portable skill carrying a Claude Code key fails lint"
fi

if with_line plugins/pr-upkeep/skills/resolve-conflict/SKILL.md 'The PR is $ARGUMENTS.'; then
  bad "the exempt skill still fails lint on a Claude Code placeholder"
else
  ok "the exempt skill still fails lint on a Claude Code placeholder"
fi

echo "==> a prompt asks for another skill by its need, never its name"

if with_line plugins/build/skills/start-ticket/SKILL.md 'Then invoke `core:project-gates` on the change.'; then
  bad "a prompt naming another skill fails lint"
else
  ok "a prompt naming another skill fails lint"
fi

if with_line plugins/hygiene/skills/improve-codebase-architecture/HTML-REPORT.md 'Paths come from `core:working-files`.'; then
  bad "a skill's supporting file naming another skill fails lint"
else
  ok "a skill's supporting file naming another skill fails lint"
fi

if with_frontmatter plugins/build/skills/stop-ticket/SKILL.md 'description: Use when `build:new-pull-request` hands off.'; then
  bad "a description naming another skill fails lint"
else
  ok "a description naming another skill fails lint"
fi

if with_line plugins/build/skills/start-ticket/SKILL.md 'Launch the `build:verifier` agent on it.'; then
  ok "a prompt naming an agent passes"
else
  bad "a prompt naming an agent passes"
fi

if with_line plugins/core/skills/project-gates/SKILL.md 'Callers ask `core:project-gates` for this.'; then
  ok "a skill naming itself passes"
else
  bad "a skill naming itself passes"
fi

if with_line plugins/build/skills/start-ticket/SKILL.md 'A person resumes it with `/build:walk-ticket <n>`.'; then
  ok "a command a person types, with its leading /, passes"
else
  bad "a command a person types, with its leading /, passes"
fi

echo "==> a vendored skill has its row in its own plugin's README"

without_lines() { # file pattern -> exit status of lint with lines matching pattern removed
  local f="$COPY/$1" keep rc
  keep="$(mktemp)"
  cp "$f" "$keep"
  grep -v -- "$2" "$keep" >"$f"
  lint
  rc=$?
  cp "$keep" "$f"
  rm -f "$keep"
  return "$rc"
}

if without_lines plugins/hygiene/README.md '^| `improve-codebase-architecture` |'; then
  bad "a vendored skill with no row in its plugin's README fails lint"
else
  ok "a vendored skill with no row in its plugin's README fails lint"
fi

echo "==> no plugin declares a version"

# A release is a tag users pin to (ADR 0030); a version would freeze every
# install on the main line until someone raised it (ADR 0006).
with_version() { # json-file python-statement-on-data -> exit status of lint with it applied
  local f="$COPY/$1" keep rc
  keep="$(mktemp)"
  cp "$f" "$keep"
  python3 -c 'import json, sys
p = sys.argv[1]; data = json.load(open(p)); exec(sys.argv[2])
json.dump(data, open(p, "w"), indent=2)' "$f" "$2"
  lint
  rc=$?
  cp "$keep" "$f"
  rm -f "$keep"
  return "$rc"
}

if with_version plugins/core/.claude-plugin/plugin.json 'pass' \
  && with_version .claude-plugin/marketplace.json 'pass'; then
  ok "rewriting a manifest unchanged passes"
else
  bad "rewriting a manifest unchanged passes"
fi

if with_version plugins/core/.claude-plugin/plugin.json 'data["version"] = "1.0.0"'; then
  bad "a version in a plugin.json fails lint"
else
  ok "a version in a plugin.json fails lint"
fi

if with_version .claude-plugin/marketplace.json 'next(p for p in data["plugins"] if p["name"] == "core")["version"] = "1.0.0"'; then
  bad "a version in a marketplace entry fails lint"
else
  ok "a version in a marketplace entry fails lint"
fi

echo "==> setup owns the label list, and its sections match the READMEs'"

# A copy of a label setup already lists is the drift that matters: it agrees
# today, so nothing else would notice the day it stops.
README_MD="$COPY/README.md"
keep="$(mktemp)"
cp "$README_MD" "$keep"
printf '\n%s\n' "$(grep -m1 '^gh label create ' "$COPY/plugins/core/skills/setup/SKILL.md")" >>"$README_MD"
out="$(cd "$COPY" && ./scripts/lint.sh 2>&1)"
rc=$?
cp "$keep" "$README_MD"
rm -f "$keep"
if [ "$rc" -ne 0 ] && printf '%s\n' "$out" | grep -q 'the label list lives only in /core:setup'; then
  ok "a label line in README.md fails lint with a message"
else
  bad "a label line in README.md fails lint with a message"
fi

with_line_after() { # file line-to-match line -> exit status of lint with line inserted after it
  local f="$COPY/$1" keep rc
  keep="$(mktemp)"
  cp "$f" "$keep"
  awk -v m="$2" -v line="$3" '{print} $0 == m {print line}' "$keep" >"$f"
  lint
  rc=$?
  cp "$keep" "$f"
  rm -f "$keep"
  return "$rc"
}

# Appending would land under the README's last heading, outside the list.
if with_line_after plugins/pr-upkeep/README.md '`## Auto-merge`, `## Hold check`, `## Ship gate`.' 'And `## Foo`.'; then
  bad "a section a plugin README reads that setup never mentions fails lint"
else
  ok "a section a plugin README reads that setup never mentions fails lint"
fi

# Under pipefail a grep that matches nothing could end lint before it says why.
SETUP_MD="$COPY/plugins/core/skills/setup/SKILL.md"
keep="$(mktemp)"
cp "$SETUP_MD" "$keep"
grep -v '^gh label create ' "$keep" >"$SETUP_MD"
out="$(cd "$COPY" && ./scripts/lint.sh 2>&1)"
rc=$?
cp "$keep" "$SETUP_MD"
rm -f "$keep"
if [ "$rc" -ne 0 ] && printf '%s\n' "$out" | grep -q 'carries no gh label create line' &&
   printf '%s\n' "$out" | grep -q '^checks failed'; then
  ok "setup with no label lines fails lint with a message, and lint runs to its summary"
else
  bad "setup with no label lines fails lint with a message, and lint runs to its summary"
fi

if without_lines plugins/review/README.md '^## What it reads in `CLAUDE.md`$'; then
  bad "a plugin README without its What-it-reads heading fails lint"
else
  ok "a plugin README without its What-it-reads heading fails lint"
fi

echo
echo "$passed passed, $failed failed"
[ "$failed" -eq 0 ]

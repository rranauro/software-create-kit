#!/usr/bin/env bash
set -euo pipefail

# Everything here is a check that a drive-by PR can fail without anyone noticing
# by reading the diff: a shell script that no longer parses, a manifest that is
# no longer JSON, a skill or subagent whose frontmatter stops matching its file
# — all of which fail at load time in the harness rather than at review time — a
# plugin version that would stop installs from updating at all, a piece that
# would leave the kit without saying who wrote it, a vendored skill that dropped
# the notice its licence requires, a plugin-root bin/ that some hosts refuse
# to install, an inline skill whose model pin would
# outlive it, a kit script named by any path but the plugin's agent-scripts/,
# copies of one kit script in two plugins that have drifted apart,
# a `<plugin>:` name that resolves to no piece that plugin or a dependency it
# declares ships, a prompt that names another skill rather than asking for it
# by its need, a portable skill that would only load in Claude Code, and a
# setup command whose labels or sections have drifted from the READMEs'.
#
# Shape only, and it stays under a second so it is worth running before every
# push. Behaviour is asserted in tests/, which CI runs as its own step.

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

# Plugins installable outside Claude Code, through the Agent Skills `skills`
# CLI. Another agent reads only the Agent Skills spec's frontmatter keys and
# expands none of Claude Code's placeholders, so a skill here that leans on
# either behaves one way in Claude Code and another everywhere else.
PORTABLE_PLUGINS="plan rails pr-upkeep"
SPEC_KEYS=" name description license compatibility metadata allowed-tools "
# A skill in a portable plugin that is never installed outside Claude Code may
# keep Claude Code's own frontmatter keys. resolve-conflict is person-run and
# pinned to Sonnet, so it needs `model:` and `disable-model-invocation:`, and
# the README installs only its siblings through the `skills` CLI. It is exempt
# from the key check alone: a placeholder or an overlong description still fails.
SPEC_KEY_EXEMPT=" pr-upkeep/resolve-conflict "

PLUGINS=""
for d in plugins/*/.claude-plugin/plugin.json; do
  [ -f "$d" ] || continue
  d="${d#plugins/}"
  PLUGINS+="${d%%/*} "
done

failed=0
this_failed=0
fail() {
  echo "  FAIL: $*" >&2
  failed=1
  this_failed=1
}

frontmatter_value() {
  awk -v k="$2" 'NR>1 && /^---$/{exit} $0 ~ "^"k":" {sub("^"k":[[:space:]]*",""); print; exit}' "$1"
}

# Frontmatter that does not open on line 1 is read as body text. Unclosed, the
# whole body is frontmatter, and a key written anywhere in it would satisfy
# every check that reads one.
check_fences() {
  [ "$(head -1 "$1")" = "---" ] || { fail "$1 does not open with ---"; return 1; }
  awk 'NR>1 && /^---$/{f=1; exit} END{exit !f}' "$1" ||
    { fail "$1 never closes its frontmatter with ---"; return 1; }
}

# A skill and a subagent fail the same way, at load and with nothing said: a
# file with no name or description is dropped. A name that differs from where
# the file lives answers to something other than what its path advertises.
check_frontmatter() {
  local md="$1" expected="$2" name desc
  check_fences "$md" || return 1

  name="$(frontmatter_value "$md" name)"
  desc="$(frontmatter_value "$md" description)"

  [ -n "$name" ] || fail "$md has no name in its frontmatter"
  [ -n "$desc" ] || fail "$md has no description in its frontmatter"
  if [ -n "$name" ] && [ "$name" != "$expected" ]; then
    fail "$md declares name '$name' but lives at '$expected'"
  fi
}

# plugins/plan/README.md#every-piece-names-its-author has why, and the line.
KIT_LICENSE='MIT — Copyright (c) 2026 Ron Ranauro, https://github.com/rranauro/software-create-kit'

check_kit_license() {
  local license
  license="$(frontmatter_value "$1" license)"
  [ "$license" = "$KIT_LICENSE" ] ||
    fail "$1 does not carry the kit's license: line — see plugins/plan/README.md#every-piece-names-its-author"
}

# A vendored line is derived, not just checked for citations: MIT, then each
# notice file's own Copyright line with the file named after it, then the kit's
# claim if the kit changed the text. Deriving it from the files is what fails a
# dropped ancestor, a wrong holder, or other terms, rather than only a dropped
# LICENSE.
check_vendored_license() {
  local skill="$1" md="$1/SKILL.md" license n holder ancestors="" credits notices=0
  license="$(frontmatter_value "$md" license)"
  [ -n "$license" ] || {
    fail "$md is vendored but names no license: in its frontmatter — see plugins/plan/README.md#vendoring"
    return
  }
  for n in "$skill"/LICENSE "$skill"/LICENSE-*; do
    [ -f "$n" ] || continue
    notices=$((notices + 1))
    holder="$(grep -m1 '^Copyright' "$n")" ||
      { fail "${n} carries no Copyright line to credit"; continue; }
    ancestors="${ancestors:+$ancestors, }$holder (${n##*/})"
  done
  # An unchanged fork claims nothing, so the kit's clause is the one optional part.
  [ "$license" = "MIT — $ancestors" ] ||
    [ "$license" = "MIT — $ancestors; changes ${KIT_LICENSE#MIT — }" ] ||
    fail "$md's license: should read 'MIT — $ancestors', followed by '; changes ${KIT_LICENSE#MIT — }' where the kit changed it"
  # Each credits entry is an ancestor, so the two counts move together.
  credits="$(awk 'NR>1 && /^---$/{exit} /^[[:space:]]+- skill:/{c++} END{print c+0}' "$md")"
  [ "$credits" -eq 0 ] || [ "$notices" -eq "$credits" ] ||
    fail "$md credits $credits upstreams but $skill carries $notices notice files"
}

echo "==> shell syntax"
while IFS= read -r f; do
  if bash -n "$f" 2>/dev/null; then
    echo "  ok   $f"
  else
    fail "$f does not parse"
    bash -n "$f" || true
  fi
done < <(find . -path ./.git -prune -o -name '*.sh' -print | sort)

echo "==> case patterns inside \$(...)"
# bash 3.2, the stock /bin/bash on macOS, takes the `)` of a case pattern inside
# a command substitution as the end of the substitution. It parses that text
# only when the line runs, so `bash -n` passes it, the shell syntax check above
# passes it, and the run goes on past the failed substitution with whatever
# output it got. A leading `(` on every such pattern is the form 3.2 reads
# right. The behaviour suites run under a newer bash and cannot see this, so
# this check is the only guard. It reads each file as a stream rather than by
# line because a substitution spans lines; comments, quotes and heredoc bodies
# are skipped so their parentheses do not count.
this_failed=0
# The program is read into a variable rather than written as a heredoc inside
# the substitution, which bash 3.2 cannot parse.
read -r -d '' case_scan <<'PY' || true
import sys

def scan(path):
    s = open(path, encoding="utf-8", errors="replace").read()
    n = len(s)
    hits = []
    # Contexts: ["top"], ["dq"], ["sub"] for $(...), ["paren"],
    # ["case", state] where state is head, pat or body.
    stack = [["top"]]
    heredocs = []
    word = ""
    cmd_start = True
    i = 0
    line = 1

    def in_sub():
        return any(c[0] == "sub" for c in stack)

    def end_word():
        nonlocal word, cmd_start
        w, word = word, ""
        if not w:
            return
        top = stack[-1]
        if top[0] == "case" and top[1] == "head":
            if w == "in":
                top[1] = "pat"
                cmd_start = False
            return
        if top[0] == "case" and top[1] == "body" and w == "esac" and cmd_start:
            stack.pop()
            cmd_start = False
            return
        if w == "case" and cmd_start:
            stack.append(["case", "head"])
            cmd_start = False
            return
        cmd_start = w in ("then", "do", "else", "elif", "if", "while", "until", "!", "{", "}", "time")

    def skip_heredocs(j):
        # j sits just past a newline; skip each pending body through its terminator.
        nonlocal line
        while heredocs:
            delim, strip = heredocs.pop(0)
            while j < n:
                e = s.find("\n", j)
                e = n if e < 0 else e
                text = s[j:e]
                j = e + 1
                line += 1
                if (text.lstrip("\t") if strip else text) == delim:
                    break
        return j

    while i < n:
        c = s[i]
        top = stack[-1]
        kind = top[0]

        if c == "\n":
            end_word()
            line += 1
            i += 1
            if kind not in ("dq", "brace"):
                cmd_start = True
                if heredocs:
                    i = skip_heredocs(i)
            continue

        if kind == "brace":
            # A parameter expansion's word can hold a command substitution.
            if c == "\\":
                i += 2
            elif c == "}":
                stack.pop()
                word += "v"
                i += 1
            elif c == "'":
                e = s.find("'", i + 1)
                e = n if e < 0 else e
                line += s.count("\n", i, e)
                i = e + 1
            elif c == "\"":
                stack.append(["dq"])
                i += 1
            elif s.startswith("${", i):
                stack.append(["brace"])
                i += 2
            elif s.startswith("$(", i):
                stack.append(["paren"] if s.startswith("$((", i) else ["sub"])
                word = ""
                cmd_start = True
                i += 2
            else:
                i += 1
            continue

        if kind == "dq":
            if c == "\\":
                if i + 1 < n and s[i + 1] == "\n":
                    line += 1
                i += 2
            elif c == "\"":
                stack.pop()
                i += 1
            elif s.startswith("$(", i):
                stack.append(["paren"] if s.startswith("$((", i) else ["sub"])
                word = ""
                cmd_start = True
                i += 2
            else:
                i += 1
            continue

        if kind == "case" and top[1] == "pat":
            if c in " \t;":
                i += 1
                continue
            if c == "#":
                e = s.find("\n", i)
                i = n if e < 0 else e
                continue
            if s.startswith("esac", i) and (i + 4 == n or s[i + 4] in " \t\n;)|&"):
                stack.pop()
                cmd_start = False
                i += 4
                continue
            if c == "(":
                i += 1
            elif in_sub():
                hits.append(line)
            # Read the pattern through its closing paren.
            depth = 0
            while i < n:
                c = s[i]
                if c == "\\":
                    i += 2
                    continue
                if c == "\n":
                    line += 1
                elif c in "'\"":
                    e = s.find(c, i + 1)
                    line += s.count("\n", i, n if e < 0 else e)
                    i = n if e < 0 else e + 1
                    continue
                elif c == "[":
                    # A bracket expression may hold a literal paren.
                    j = i + 1
                    if j < n and s[j] in "!^":
                        j += 1
                    if j < n and s[j] == "]":
                        j += 1
                    while j < n and s[j] not in "]\n":
                        j += 1
                    if j < n and s[j] == "]":
                        i = j + 1
                        continue
                elif c == "(":
                    depth += 1
                elif c == ")":
                    if depth == 0:
                        i += 1
                        break
                    depth -= 1
                i += 1
            top[1] = "body"
            cmd_start = True
            continue

        if c == "\\":
            word += "x"
            if i + 1 < n and s[i + 1] == "\n":
                line += 1
            i += 2
            continue
        if c == "#" and not word:
            e = s.find("\n", i)
            i = n if e < 0 else e
            continue
        if c == "'":
            start = i + 1
            if word.endswith("$"):
                j = start
                while j < n and s[j] != "'":
                    j += 2 if s[j] == "\\" else 1
                e = j
            else:
                e = s.find("'", start)
                e = n if e < 0 else e
            line += s.count("\n", i, e)
            word += "q"
            i = e + 1
            continue
        if c == "\"":
            word += "q"
            stack.append(["dq"])
            i += 1
            continue
        if c == "`":
            e = s.find("`", i + 1)
            e = n if e < 0 else e
            line += s.count("\n", i, e)
            word += "q"
            i = e + 1
            continue
        if s.startswith("${", i):
            stack.append(["brace"])
            i += 2
            continue
        if s.startswith("$(", i):
            end_word()
            stack.append(["paren"] if s.startswith("$((", i) else ["sub"])
            cmd_start = True
            i += 2
            continue
        if s.startswith("<<<", i):
            end_word()
            i += 3
            continue
        if s.startswith("<<", i):
            end_word()
            j = i + 2
            strip = j < n and s[j] == "-"
            if strip:
                j += 1
            while j < n and s[j] in " \t":
                j += 1
            k = j
            while k < n and s[k] not in " \t\n;|&<>()":
                k += 1
            delim = s[j:k].replace("'", "").replace("\"", "").replace("\\", "")
            if delim:
                heredocs.append((delim, strip))
            i = k
            continue
        if c == "(":
            end_word()
            stack.append(["paren"])
            cmd_start = True
            i += 1
            continue
        if c == ")":
            end_word()
            if kind in ("sub", "paren"):
                stack.pop()
            cmd_start = False
            i += 1
            continue
        if kind == "case" and top[1] == "body" and s.startswith((";;", ";&"), i):
            end_word()
            top[1] = "pat"
            i += 3 if s.startswith(";;&", i) else 2
            continue
        if c in ";&|":
            end_word()
            cmd_start = True
            i += 1
            continue
        if c in " \t<>":
            end_word()
            i += 1
            continue
        word += c
        i += 1
    end_word()
    return hits

for p in sys.argv[1:]:
    for ln in scan(p):
        print("%s:%d" % (p, ln))
PY
# Captured rather than streamed, so a crash in the scan fails the check instead
# of reading as no hits.
if hits="$(python3 -c "$case_scan" $(find plugins scripts -path '*/.claude/worktrees' -prune -o -name '*.sh' -print | sort))"; then
  while IFS= read -r hit; do
    [ -z "$hit" ] || fail "$hit: a case pattern inside \$(...) without a leading ( — bash 3.2 ends the substitution at its ) — write (pattern)"
  done <<< "$hits"
else
  fail "the case-pattern scan did not run"
fi
[ "$this_failed" -eq 1 ] || echo "  ok   every case pattern inside \$(...) opens with ("

echo "==> json manifests"
while IFS= read -r f; do
  # python3 over jq: it ships on macOS and every GitHub runner, jq does not.
  if python3 -c 'import json,sys; json.load(open(sys.argv[1]))' "$f" 2>/dev/null; then
    echo "  ok   $f"
  else
    fail "$f is not valid JSON"
  fi
done < <(find . -path ./.git -prune -o -name '*.json' -print | sort)

echo "==> plugin versioning"
# A version anywhere pins installs to it until someone raises it; with none, an
# install tracks the commit. ADR 0006 has why.
# Each program is read into a variable first: bash 3.2 cannot parse a heredoc
# inside a command substitution.
read -r -d '' version_scan <<'PY' || true
import glob, json, sys
try:
    market = json.load(open(".claude-plugin/marketplace.json"))
    plugins = [json.load(open(f)) for f in sorted(glob.glob("plugins/*/.claude-plugin/plugin.json"))]
except (OSError, ValueError):
    sys.exit(2)  # the json manifests check already names the cause
for plugin in plugins:
    entries = [p for p in market.get("plugins", []) if p.get("name") == plugin.get("name")]
    if "version" in plugin or any("version" in p for p in entries):
        print(plugin.get("name"))
PY
rc=0
versioned="$(python3 -c "$version_scan")" || rc=$?
if [ "$rc" -eq 2 ]; then
  echo "  skip a manifest is unreadable"
elif [ -n "$versioned" ]; then
  for p in $versioned; do
    fail "$p declares a version in plugin.json or marketplace.json; the commit is its version"
  done
else
  echo "  ok   no plugin declares a version"
fi

echo "==> marketplace and plugin manifests agree"
# A marketplace entry with no manifest behind it fails at install, and a
# dependency on a plugin the marketplace does not list cannot be installed, so
# installing the plugin that declares it fails too. Dependencies run one way:
# a portable plugin installs outside Claude Code, where no dependency is
# installed for it, so it may depend only on another portable one; and a cycle
# means no plugin in it sits below the others.
read -r -d '' manifest_scan <<'PY' || true
import json, os, sys
portable = set(sys.argv[1].split())
deps = {}
try:
    market = json.load(open(".claude-plugin/marketplace.json"))
except (OSError, ValueError):
    sys.exit(2)
listed = {p.get("name") for p in market.get("plugins", [])}
for name in sorted(n for n in listed if n):
    manifest = "plugins/%s/.claude-plugin/plugin.json" % name
    if not os.path.isfile(manifest):
        print("marketplace.json lists %s, but %s does not exist" % (name, manifest))
        continue
    try:
        plugin = json.load(open(manifest))
    except ValueError:
        continue  # the json manifests check already names it
    if plugin.get("name") != name:
        print("%s declares name '%s' but marketplace.json lists it as %s" % (manifest, plugin.get("name"), name))
    deps[name] = []
    for dep in plugin.get("dependencies", []):
        dep = dep.get("name") if isinstance(dep, dict) else dep
        deps[name].append(dep)
        if dep not in listed:
            print("%s depends on %s, which marketplace.json does not list" % (manifest, dep))
        if name in portable and dep not in portable:
            print("%s is portable but depends on %s, which is not" % (manifest, dep))
def cycle(node, path):
    if node in path:
        return path[path.index(node):] + [node]
    for dep in deps.get(node, []):
        found = cycle(dep, path + [node])
        if found:
            return found
    return None
seen = set()
for name in sorted(deps):
    found = cycle(name, [])
    if found and frozenset(found) not in seen:
        seen.add(frozenset(found))
        print("dependencies form a cycle: %s" % " -> ".join(found))
PY
rc=0
mismatch="$(python3 -c "$manifest_scan" "$PORTABLE_PLUGINS")" || rc=$?
this_failed=0
if [ "$rc" -eq 2 ]; then
  echo "  skip marketplace.json is unreadable"
else
  while IFS= read -r m; do
    [ -z "$m" ] || fail "$m"
  done <<< "$mismatch"
  [ "$this_failed" -eq 1 ] || echo "  ok   every listed plugin has its manifest, and every dependency is listed"
fi

echo "==> no plugin-root bin/"
# claude.ai and Cowork refuse to install a plugin with one, and the PATH entry
# Claude Code gives it is the agent's Bash, never the operator's terminal — so
# it would cost the kit those installs without giving the operator a command.
# docs/adr/0013 records both.
this_failed=0
for d in plugins/*/bin; do
  [ -e "$d" ] || [ -L "$d" ] || continue
  fail "$d is a plugin-root bin/, which claude.ai and Cowork refuse at install — see docs/adr/0013"
done
[ "$this_failed" -eq 1 ] || echo "  ok   no plugin ships a bin/"

echo "==> skill frontmatter"
for skill in plugins/*/skills/*/; do
  [ -d "$skill" ] || continue
  skill="${skill%/}"
  dir_name="$(basename "$skill")"
  md="$skill/SKILL.md"
  this_failed=0

  [ -f "$md" ] || { fail "$skill has no SKILL.md"; continue; }

  check_frontmatter "$md" "$dir_name" || continue

  # A skill's model or effort override lasts for the rest of the turn, not the
  # rest of the skill, so an inline skill that names one carries its caller onto
  # it. Only one that runs isolated may, or one only a person can start, since
  # their invocation is the start of its turn and no caller's turn is left to
  # carry. docs/editing-the-kit.md has the rule.
  if awk 'NR>1 && /^---$/{exit} /^(model|effort):/{f=1; exit} END{exit !f}' "$md" &&
     ! awk 'NR>1 && /^---$/{exit} /^context:[[:space:]]*fork[[:space:]]*$/{f=1; exit} END{exit !f}' "$md" &&
     ! awk 'NR>1 && /^---$/{exit} /^disable-model-invocation:[[:space:]]*true[[:space:]]*$/{f=1; exit} END{exit !f}' "$md"; then
    fail "$md names a model or effort but runs inline — only a forked or person-only skill may; see docs/editing-the-kit.md#only-work-that-starts-its-own-turn-names-a-model"
  fi

  # A hand-copied skill passes every check above while dropping the notice its
  # licence requires to travel with it, and drops out of the one list that
  # answers "what is not ours?". A sidecar or a credits block is the skill
  # saying it came from elsewhere, so both halves are checkable from there.
  if [ -f "$skill/UPSTREAM" ] || awk 'NR>1 && /^---$/{exit} /^[[:space:]]+credits:/{f=1; exit} END{exit !f}' "$md"; then
    [ -f "$skill/LICENSE" ] ||
      fail "$skill credits an upstream but carries no LICENSE — see plugins/plan/README.md#vendoring"
    # The row lives in the README of the plugin that ships the skill, beside
    # what that plugin says about it.
    vendored_readme="${skill%/skills/*}/README.md"
    grep -q "^| \`$dir_name\` |" "$vendored_readme" ||
      fail "$skill credits an upstream but has no row in $vendored_readme — see plugins/plan/README.md#vendoring"
    check_vendored_license "$skill"
  else
    check_kit_license "$md"
  fi

  plugin="${skill#plugins/}"
  plugin="${plugin%%/*}"
  case " $PORTABLE_PLUGINS " in *" $plugin "*)
    case "$SPEC_KEY_EXEMPT" in *" $plugin/$dir_name "*) ;; *)
      for key in $(awk 'NR>1 && /^---$/{exit} NR>1 && /^[A-Za-z0-9_-]+:/{sub(/:.*/,""); print}' "$md"); do
        case "$SPEC_KEYS" in *" $key "*) ;; *)
          fail "$md carries '$key:', which is not an Agent Skills key — $plugin installs outside Claude Code, where it means nothing" ;;
        esac
      done
      ;;
    esac
    [ "$(frontmatter_value "$md" description | wc -m)" -le 1025 ] ||
      fail "$md has a description over the Agent Skills limit of 1024 characters"
    if grep -nE '\$ARGUMENTS|\$\{CLAUDE_[A-Z_]+\}|^!`|[[:space:]]!`' "$md" >/dev/null; then
      fail "$md uses a Claude Code placeholder or injection, which no other agent expands — $plugin installs outside Claude Code"
    fi
    ;;
  esac

  [ "$this_failed" -eq 1 ] || echo "  ok   $md"
done

echo "==> agent frontmatter"
for md in plugins/*/agents/*.md; do
  [ -f "$md" ] || continue
  this_failed=0
  check_frontmatter "$md" "$(basename "$md" .md)" || continue
  check_kit_license "$md"
  [ "$this_failed" -eq 1 ] || echo "  ok   $md"
done

echo "==> command frontmatter"
for md in plugins/*/commands/*.md; do
  [ -f "$md" ] || continue
  this_failed=0
  check_fences "$md" || continue
  check_kit_license "$md"
  [ "$this_failed" -eq 1 ] || echo "  ok   $md"
done

echo "==> kit script paths"
# A prompt file runs in whatever project installed the plugin, where a
# repo-relative path to a kit script names nothing — and it still works from
# this checkout, so nothing here would ever notice. One path for every kit
# script is also one path a session's allow rules can name, so a run with
# nobody to answer a permission prompt is not stalled by a call its rules never
# saw. A kit script is known by its name, wherever in the
# plugin it sits: checking only names the expected directory holds would pass
# every prompt still naming a directory the script has left.
# tests/<name>.sh is a script's suite, not it.
# Each plugin is checked against its own scripts: CLAUDE_PLUGIN_ROOT is the
# root of the plugin whose prompt is running.
this_failed=0
prompt_dirs() { # plugin dir -> its prompt directories that exist
  local d
  for d in "$1/commands" "$1/agents" "$1/skills"; do
    [ -d "$d" ] && echo "$d"
  done
}
for plugin in $PLUGINS; do
  kit_scripts=" "
  for f in plugins/$plugin/agent-scripts/*.sh plugins/$plugin/lib/*.sh; do
    [ -f "$f" ] && kit_scripts+="${f##*/} "
  done
  [ "$kit_scripts" = " " ] && continue
  dirs="$(prompt_dirs "plugins/$plugin")"
  [ -n "$dirs" ] || continue
  while IFS= read -r hit; do
    [ -n "$hit" ] || continue
    path="${hit#*:*:}"
    name="${path##*/}"
    case "$kit_scripts" in *" $name "*) ;; *) continue ;; esac
    [ "$path" = "tests/$name" ] && continue
    [ "$path" = "\${CLAUDE_PLUGIN_ROOT}/agent-scripts/$name" ] ||
      fail "${hit%:"$path"} runs $path — name it \${CLAUDE_PLUGIN_ROOT}/agent-scripts/$name"
  done < <(grep -rnoE --include='*.md' '[^[:space:]`"'"'"'(]*/[A-Za-z0-9_.-]+\.sh' $dirs)
done
[ "$this_failed" -eq 1 ] || echo "  ok   prompt files name kit scripts from \${CLAUDE_PLUGIN_ROOT}/agent-scripts/"

echo "==> shared kit scripts match"
# A plugin runs only scripts under its own root, so a script two plugins call
# ships once in each. Its suite runs one copy, and an edit to that copy alone
# would leave the other plugin running behaviour nothing tests any more.
this_failed=0
first_copy=" "
for f in plugins/*/agent-scripts/*.sh; do
  [ -f "$f" ] || continue
  name="${f##*/}"
  seen=""
  for g in $first_copy; do
    [ "${g##*/}" = "$name" ] && { seen="$g"; break; }
  done
  if [ -z "$seen" ]; then
    first_copy+="$f "
  elif ! cmp -s "$seen" "$f"; then
    fail "$f differs from $seen — a script two plugins ship is one script; copy the change to both"
  fi
done
[ "$this_failed" -eq 1 ] || echo "  ok   every agent-script two plugins ship is byte-identical"

echo "==> no nested commands in prompts"
# A run with nobody to answer a permission prompt is stalled by a Bash call the
# session's allow rules cannot match. A call that nests one command in another
# never matches a simple allow rule, however allowed the inner command is — and
# where a person approves the prompt, nothing would notice. A prompt splits the
# lookup into its own call, or moves the step into an agent-script. The heredoc
# commit message is the one nested form that runs. Prose describing the rule
# names the form in words, so this stays a plain match.
this_failed=0
heredoc_token='"$(cat <<'"'"'EOF'"'"
while IFS= read -r hit; do
  # Only the permitted token is exempt; whatever else the line nests still fails.
  left="${hit//"$heredoc_token"/}"
  case "$left" in *'$('*|*'<('*) ;; *) continue ;; esac
  rest="${hit#*:}"
  fail "${hit%%:*}:${rest%%:*} nests a command, which no simple allow rule matches — split it into separate calls or move it into an agent-script"
done < <(for plugin in $PLUGINS; do
  dirs="$(prompt_dirs "plugins/$plugin")"
  [ -z "$dirs" ] || grep -rnE --include='*.md' '\$\(|<\(' $dirs
done)
[ "$this_failed" -eq 1 ] || echo "  ok   no prompt file nests a command"

echo "==> plugin names resolve"
# A `<plugin>:` name that matches no piece is loaded by nothing and says so
# nowhere: the harness drops a reference it cannot resolve without a word. That
# is how a moved or renamed piece goes on being named, so every one must resolve
# to a skill, command or agent its plugin still ships. And it must be a plugin
# the naming one can count on being installed — itself, or one it declares in
# `dependencies` — since a piece of any other reaches nothing wherever that
# plugin is absent; that is what keeps dependencies running one way. The
# maintenance plugin is one this repo does not ship, so no prompt names it.
# Only names of plugins this repo ships, and maintenance, are read, so prose
# such as `note:this` is not mistaken for one. A workflow script launches its
# agents by name too, so it is read alongside the prompts.
this_failed=0
names="maintenance"
for p in $PLUGINS; do names+="|$p"; done
for plugin in $PLUGINS; do
  deps=" $plugin $(python3 -c 'import json,sys
for d in json.load(open(sys.argv[1])).get("dependencies", []):
    print(d.get("name") if isinstance(d, dict) else d)' "plugins/$plugin/.claude-plugin/plugin.json" 2>/dev/null | tr '\n' ' ')"
  while IFS=: read -r file line hit; do
    [ -n "$file" ] || continue
    name="${hit#*:}"
    owner="${hit%%:*}"
    owner="${owner##*[^a-z0-9-]}"
    case "$hit" in
      *maintenance:*) fail "$file:$line names maintenance:$name, a piece of a plugin no plugin here names"; continue ;;
    esac
    o="plugins/$owner"
    if ! { [ -d "$o/skills/$name" ] || [ -f "$o/commands/$name.md" ] || [ -f "$o/agents/$name.md" ]; }; then
      fail "$file:$line names $owner:$name, which no plugin ships"
    elif case "$deps" in *" $owner "*) false ;; *) true ;; esac; then
      fail "$file:$line names $owner:$name, but $plugin does not declare $owner in its dependencies"
    fi
  done < <(grep -rnoE --include='*.md' --include='*.sh' --include='*.js' "(^|[^a-z0-9-])($names):[a-z0-9][a-z0-9-]*" "plugins/$plugin")
done
[ "$this_failed" -eq 1 ] || echo "  ok   every plugin: name resolves within its plugin or a declared dependency, and none names the maintenance plugin"

echo "==> prompts ask for a skill by its need"
# A prompt that names another skill is edited with every rename or split of it,
# and one that names a section reads a layout rather than what the skill offers.
# A skill is selected by its description, so a caller states its need. Only
# prompts are scanned: the skill's own frontmatter, its plugin's README and the
# docs, which index and explain the pieces, may name it. An agent is
# launched by name, so its name never fails here; nor does a command a person is
# told to type, which carries its leading `/`; nor a skill naming itself.
this_failed=0
read -r -d '' need_scan <<'PY' || true
import glob, os, re, sys
plugins = sorted(p.split("/")[1] for p in glob.glob("plugins/*/.claude-plugin/plugin.json"))
skills = {p: {s.split("/")[3] for s in glob.glob("plugins/%s/skills/*/SKILL.md" % p)} for p in plugins}
named = re.compile(r"(?:^|[^a-z0-9/-])(%s):([a-z0-9][a-z0-9-]*)" % "|".join(map(re.escape, plugins)))
for p in plugins:
    for kind in ("skills", "agents", "commands"):
        for root, _, files in sorted(os.walk("plugins/%s/%s" % (p, kind))):
            for f in sorted(files):
                if not f.endswith(".md"):
                    continue
                path = os.path.join(root, f)
                lines = open(path, encoding="utf-8").read().split("\n")
                fm = lines[0] == "---"
                for n, line in enumerate(lines, 1):
                    if fm and n > 1 and line == "---":
                        fm = False
                    if fm and line.startswith("name:"):
                        continue
                    for owner, name in named.findall(line):
                        if name in skills.get(owner, ()) and not path.startswith("plugins/%s/skills/%s/" % (owner, name)):
                            print("%s:%d names the skill %s:%s" % (path, n, owner, name))
PY
if hits="$(python3 -c "$need_scan")"; then
  while IFS= read -r hit; do
    [ -z "$hit" ] || fail "$hit — state the need its description answers instead, as CLAUDE.md says"
  done <<< "$hits"
else
  fail "the skill-name scan did not run"
fi
[ "$this_failed" -eq 1 ] || echo "  ok   no prompt names another skill"

SETUP=plugins/core/skills/setup/SKILL.md

echo "==> setup's labels match the README's"
# The setup command prints the labels a repo lacks, and the README's by-hand
# block is its fallback. Two copies of one list drift, and each still reads as
# complete, so an owner who followed one would miss a label the other creates.
this_failed=0
if [ -f "$SETUP" ]; then
  # grep finding nothing must reach the fail below, not end lint under pipefail.
  readme_labels="$( { grep '^gh label create ' README.md || true; } | sort -u)"
  setup_labels="$( { grep '^gh label create ' "$SETUP" || true; } | sort -u)"
  [ -n "$readme_labels" ] || fail "README.md carries no gh label create line"
  [ -n "$setup_labels" ] || fail "$SETUP carries no gh label create line"
  while IFS= read -r l; do
    [ -z "$l" ] || fail "README.md has '$l', which $SETUP lacks"
  done < <(comm -23 <(printf '%s\n' "$readme_labels") <(printf '%s\n' "$setup_labels"))
  while IFS= read -r l; do
    [ -z "$l" ] || fail "$SETUP has '$l', which README.md lacks"
  done < <(comm -13 <(printf '%s\n' "$readme_labels") <(printf '%s\n' "$setup_labels"))
else
  fail "$SETUP does not exist"
fi
[ "$this_failed" -eq 1 ] || echo "  ok   README.md and $SETUP list the same gh label create lines"

echo "==> setup covers every section a plugin reads"
# A plugin that starts reading a new section lists it in its README; setup has
# to report it too, or a project's owner is never told the setting exists.
this_failed=0
if [ -f "$SETUP" ]; then
  for readme in plugins/*/README.md; do
    # A renamed heading would leave nothing to read, and the check would pass.
    grep -q '^## What it reads in `CLAUDE.md`$' "$readme" || {
      fail "$readme has no '## What it reads in \`CLAUDE.md\`' heading to check setup against"
      continue
    }
    while IFS= read -r section; do
      [ -n "$section" ] || continue
      grep -qF "\`$section\`" "$SETUP" ||
        fail "$readme reads $section, which $SETUP never mentions"
    done < <(awk '/^## What it reads in `CLAUDE.md`/{f=1; next} f && /^## /{exit} f' "$readme" |
      grep -oE '`## [^`]+`' | tr -d '`' | sort -u)
  done
fi
[ "$this_failed" -eq 1 ] || echo "  ok   every section a plugin README reads appears in $SETUP"

echo
if [ "$failed" -eq 0 ]; then
  echo "all checks passed"
else
  echo "checks failed" >&2
fi
exit "$failed"

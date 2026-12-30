#!/usr/bin/env bash
# Installs the AI Engineering Playbook for EVERY session on this machine (all repos, all new sessions).
#   1. Library        -> ~/.ai-playbook   (master location)
#   2. Claude Code    -> ~/.claude/CLAUDE.md (managed block), ~/.claude/commands/ai-*.md,
#                        ~/.claude/settings.json (deny-list; rules load once per session, no per-prompt hook)
#   3. Codex CLI      -> ~/.codex/AGENTS.md (managed block) + ~/.codex/prompts/ai-*.md   (if detected)
#   4. Gemini CLI     -> ~/.gemini/GEMINI.md (managed block) + ~/.gemini/commands/ai-*.toml (if detected)
#   5. Optional       -> --with-openspec installs the OpenSpec CLI (npm, Node >= 22.20), telemetry off
# Safe to rerun (updates in place). Originals are backed up once as *.bak-ai-playbook.
#
# Usage: ./install/install-global.sh [--tools claude,codex,gemini] [--with-openspec] [--uninstall]
#          [--no-deny-list] [--deny-skip '<rule>']... [--no-commands]
# Machine defaults can live in ~/.ai-playbook.conf (key=value; flags win). See guides/CONFIGURATION.md §2.
set -euo pipefail

KIT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PBDIR="$HOME/.ai-playbook"
PB="$PBDIR"
# On Git Bash for Windows, store a Windows-style path (C:/Users/...) so every tool can read it
if command -v cygpath >/dev/null 2>&1; then PB="$(cygpath -m "$PBDIR")"; fi
CLAUDE="$HOME/.claude"
TOOLS="claude,codex,gemini"
UNINSTALL=0
WITH_OPENSPEC=0
DENY_LIST=on
COMMANDS=on
DENY_SKIP=""   # newline-separated exact rules to leave out of the deny-list
CONF="$HOME/.ai-playbook.conf"
if [ -f "$CONF" ]; then   # key=value; '#' comments; read as data, never executed
  while IFS= read -r line || [ -n "$line" ]; do
    line="${line%$'\r'}"; case "$line" in ''|'#'*) continue ;; esac
    k="$(printf '%s' "${line%%=*}" | tr -d ' ')"; v="${line#*=}"; v="$(printf '%s' "$v" | sed 's/^ *//; s/ *$//')"
    case "$k" in
      tools) TOOLS="$v" ;;
      deny_list) DENY_LIST="$v" ;;
      commands) COMMANDS="$v" ;;
      deny_skip) DENY_SKIP="${DENY_SKIP}$v"$'\n' ;;
      *) echo "  WARN   $CONF: unknown key '$k' (ignored)" ;;
    esac
  done < "$CONF"
fi
START='<!-- ai-playbook:start (managed by ai-engineering-playbook installer; edits inside this block are overwritten) -->'
END='<!-- ai-playbook:end -->'
CMDMARK='<!-- ai-playbook-managed -->'
TOMLMARK='ai-playbook-managed'
HOOKMARK='.ai-playbook/hooks/intake-reminder.md'

while [ $# -gt 0 ]; do
  case "$1" in
    --tools) TOOLS="$2"; shift 2 ;;
    --uninstall) UNINSTALL=1; shift ;;
    --with-openspec) WITH_OPENSPEC=1; shift ;;
    --no-deny-list) DENY_LIST=off; shift ;;
    --deny-skip) DENY_SKIP="${DENY_SKIP}$2"$'\n'; shift 2 ;;
    --no-commands) COMMANDS=off; shift ;;
    *) echo "Unknown option: $1"; exit 1 ;;
  esac
done
for v in "$DENY_LIST" "$COMMANDS"; do case "$v" in on|off) ;; *) echo "deny_list/commands must be on or off (got '$v')"; exit 1 ;; esac; done
has_tool() { case ",$TOOLS," in *",$1,"*) return 0 ;; *) return 1 ;; esac; }
detected() { [ -d "$HOME/$2" ] || command -v "$1" >/dev/null 2>&1; }
expand() { sed "s#{{PB}}#$PB#g" "$1"; }
backup_once() { [ -f "$1" ] && [ ! -f "$1.bak-ai-playbook" ] && ! grep -q "ai-playbook:start" "$1" && cp "$1" "$1.bak-ai-playbook"; return 0; }
strip_block() { [ -f "$1" ] && awk -v s="ai-playbook:start" -v e="ai-playbook:end" '
  index($0,s){skip=1; next} index($0,e){skip=0; next} !skip' "$1" || true; }

set_block() {  # set_block <file> <body-file>
  local file="$1" body="$2" rest
  mkdir -p "$(dirname "$file")"; backup_once "$file"
  rest="$(strip_block "$file")"
  { [ -n "$rest" ] && printf '%s\n\n' "$rest"; printf '%s\n' "$START"; cat "$body"; printf '\n%s\n' "$END"; } > "$file.tmp"
  mv "$file.tmp" "$file"; echo "  block  $file"
}
clear_block() {
  local file="$1" rest
  [ -f "$file" ] || return 0
  rest="$(strip_block "$file")"
  if [ -n "$rest" ]; then printf '%s\n' "$rest" > "$file"; else rm -f "$file"; fi
  echo "  clean  $file"
}
remove_managed() {  # remove_managed <dir> <glob> <mark>
  [ -d "$1" ] || return 0
  for f in "$1"/$2; do [ -f "$f" ] && grep -qF "$3" "$f" && rm -f "$f"; done; return 0
}
remove_cmds() {
  remove_managed "$CLAUDE/commands" 'ai-*.md' "$CMDMARK"
  remove_managed "$HOME/.codex/prompts" 'ai-*.md' "$CMDMARK"
  remove_managed "$HOME/.gemini/commands" 'ai-*.toml' "$TOMLMARK"
}
install_md_cmds() {  # install_md_cmds <dest-dir>   (Claude Code and Codex share the Markdown format)
  remove_managed "$1" 'ai-*.md' "$CMDMARK"; mkdir -p "$1"
  for p in "$PBDIR"/prompts/ai-*.md; do { cat "$p"; printf '\n%s\n' "$CMDMARK"; } > "$1/$(basename "$p")"; done
}
install_gemini_cmds() {  # Gemini CLI custom commands: TOML, {{args}} placeholder
  local dir="$HOME/.gemini/commands" p name desc
  remove_managed "$dir" 'ai-*.toml' "$TOMLMARK"; mkdir -p "$dir"
  for p in "$PBDIR"/prompts/ai-*.md; do
    name="$(basename "$p" .md)"
    desc="$(awk 'NR==1 && $0!="---"{exit} NR>1 && $0=="---"{exit} /^description:/{sub(/^description:[ ]*/,""); print; exit}' "$p" | sed 's/\\/\\\\/g; s/"/\\"/g')"
    {
      printf '# %s (generated by ai-engineering-playbook installer)\n' "$TOMLMARK"
      printf 'description = "%s"\n' "$desc"
      printf "prompt = '''\n"
      awk 'NR==1 && $0=="---"{fm=1; next} fm && $0=="---"{fm=0; next} !fm' "$p" | sed 's/\$ARGUMENTS/{{args}}/g'
      printf "'''\n"
    } > "$dir/$name.toml"
  done
}
deny_rules() {  # the kit's deny rules, one per line, minus DENY_SKIP
  grep -E '^ *"(Read|Bash)\(' "$KIT/adapters/claude/settings.json" | sed 's/^ *"//; s/",\{0,1\} *$//' | while IFS= read -r r; do
    printf '%s' "$DENY_SKIP" | grep -qxF -- "$r" || printf '%s\n' "$r"
  done
}
write_deny_json() {  # write_deny_json <file> : kit settings.json shape with the filtered rules
  { printf '{\n  "permissions": {\n    "deny": [\n'
    deny_rules | sed 's/^/      "/; s/$/",/' | sed '$ s/,$//'
    printf '    ]\n  }\n}\n'; } > "$1"
}
merge_settings() {  # merge_settings add|remove [kit-json] : deny-list only; also strips the old (<= v3.0) per-prompt hook
  local js="$KIT/install/lib/claude_settings.js" py="$KIT/install/lib/claude_settings.py"
  local file="$CLAUDE/settings.json" kit="${2:-$KIT/adapters/claude/settings.json}"
  if [ "$1" = add ] && [ ! -s "$file" ]; then
    # No settings.json yet: write it directly (no JSON tool needed; works on a stock Mac/Linux)
    mkdir -p "$CLAUDE"; cp "$kit" "$file"
  elif command -v node >/dev/null 2>&1; then node "$js" "$1" "$file" "-" "$kit"
  elif python3 -c 'import json' >/dev/null 2>&1; then python3 -I "$py" "$1" "$file" "-" "$kit"
  else
    echo "  WARN   Neither node nor python3 found. By hand in $file: add permissions.deny from $kit"
    grep -qF "$HOOKMARK" "$file" && echo "         and delete the UserPromptSubmit hook that runs $HOOKMARK (no longer used)"
    return 0
  fi
  echo "  merge  $file"
}
install_openspec() {
  echo; echo "OpenSpec CLI (optional):"
  if ! command -v node >/dev/null 2>&1; then
    echo "  skip   Node.js not found. Install Node >= 22.20 (or: brew install openspec), then rerun with --with-openspec"; return 0
  fi
  local v major minor; v="$(node -v | sed 's/^v//')"; major="${v%%.*}"; minor="$(echo "$v" | cut -d. -f2)"
  if [ "$major" -lt 22 ] || { [ "$major" -eq 22 ] && [ "$minor" -lt 20 ]; }; then
    echo "  skip   Node v$v is too old; OpenSpec needs >= 22.20"; return 0
  fi
  echo "  run    npm install -g @fission-ai/openspec@latest"
  if ! npm install -g @fission-ai/openspec@latest; then
    echo "  FAIL   npm install failed (on macOS/Linux you may need a user-level npm prefix; see guides/OPENSPEC_CLI.md)"; return 0
  fi
  openspec config set telemetry.enabled false >/dev/null 2>&1 || true
  echo "  ok     openspec $(openspec --version 2>/dev/null) (telemetry disabled)"
  echo "  next   in a repo: openspec init   (the playbook still governs; see guides/OPENSPEC_CLI.md)"
}

# =====================================================================
if [ "$UNINSTALL" = 1 ]; then
  echo; echo "Uninstalling AI Engineering Playbook (global)"; echo
  clear_block "$CLAUDE/CLAUDE.md"; remove_cmds
  [ -f "$CLAUDE/settings.json" ] && merge_settings remove
  clear_block "$HOME/.codex/AGENTS.md"; clear_block "$HOME/.gemini/GEMINI.md"
  rm -rf "$PBDIR" && echo "  rm     $PBDIR"
  echo; echo "Done. Restart your AI sessions. Project files (docs/ai, openspec) were not touched. The OpenSpec CLI (if installed) was left in place."; exit 0
fi

echo; echo "Installing AI Engineering Playbook v$(cat "$KIT/VERSION") for all sessions"; echo

# 1. Library
rm -rf "$PBDIR"; mkdir -p "$PBDIR"
expand "$KIT/core/AI_RULES.md" > "$PBDIR/AGENTS.md"
for d in guides checklists templates prompts adapters/chatgpt governance pilot; do
  (cd "$KIT" && find "$d" -type f) | while read -r rel; do
    mkdir -p "$PBDIR/$(dirname "$rel")"; expand "$KIT/$rel" > "$PBDIR/$rel"
  done
done
for f in PLAYBOOK.md README.md TEAM_QUICKSTART.md VERSION; do [ -f "$KIT/$f" ] && cp "$KIT/$f" "$PBDIR/$f"; done
echo "  lib    $PBDIR"

# 2. Claude Code
if has_tool claude; then
  expand "$KIT/adapters/claude/CLAUDE.global.md" > "$PBDIR/.claude-block.md"
  set_block "$CLAUDE/CLAUDE.md" "$PBDIR/.claude-block.md"; rm -f "$PBDIR/.claude-block.md"
  if [ "$COMMANDS" = on ]; then install_md_cmds "$CLAUDE/commands"; echo "  cmds   $CLAUDE/commands/ai-*.md"
  else remove_managed "$CLAUDE/commands" 'ai-*.md' "$CMDMARK"; echo "  OFF    commands (commands=off)"; fi
  # Always remove the full kit list first, so a rule switched off since the last install really goes away
  [ -s "$CLAUDE/settings.json" ] && merge_settings remove >/dev/null
  if [ "$DENY_LIST" = on ]; then
    write_deny_json "$PBDIR/.deny.json"; merge_settings add "$PBDIR/.deny.json"; rm -f "$PBDIR/.deny.json"
    [ -n "$DENY_SKIP" ] && printf '%s' "$DENY_SKIP" | sed '/^$/d; s/^/  OFF    deny rule: /'
  else echo "  OFF    Claude deny-list (deny_list=off): the AI can read .env/keys and force-push. Record an ADR."; fi
fi
# 3. Codex
CODEX_ON=0; GEMINI_ON=0
if has_tool codex; then
  if detected codex .codex; then
    CODEX_ON=1; set_block "$HOME/.codex/AGENTS.md" "$PBDIR/AGENTS.md"
    if [ "$COMMANDS" = on ]; then install_md_cmds "$HOME/.codex/prompts"; echo "  cmds   ~/.codex/prompts/ai-*.md  (use as /prompts:ai-task …)"
    else remove_managed "$HOME/.codex/prompts" 'ai-*.md' "$CMDMARK"; fi
  else echo "  skip   Codex not detected (rerun after installing it)"; fi
fi
# 4. Gemini
if has_tool gemini; then
  if detected gemini .gemini; then
    GEMINI_ON=1; set_block "$HOME/.gemini/GEMINI.md" "$PBDIR/AGENTS.md"
    if [ "$COMMANDS" = on ]; then install_gemini_cmds; echo "  cmds   ~/.gemini/commands/ai-*.toml  (use as /ai-task …)"
    else remove_managed "$HOME/.gemini/commands" 'ai-*.toml' "$TOMLMARK"; fi
  else echo "  skip   Gemini CLI not detected (rerun after installing it)"; fi
fi
[ "$WITH_OPENSPEC" = 1 ] && install_openspec

# Record what is on/off (read by humans and by the AI at session start)
{
  echo "# Install settings (written by the installer; do not edit; change ~/.ai-playbook.conf or flags and rerun)"
  echo
  echo "- Version: $(cat "$KIT/VERSION")"
  echo "- Installed: $(date -u +%Y-%m-%dT%H:%MZ)"
  echo "- Config file: $( [ -f "$CONF" ] && echo "$CONF" || echo "none (defaults)" )"
  echo "- Tools requested: $TOOLS (Codex wired: $CODEX_ON, Gemini wired: $GEMINI_ON)"
  echo "- Slash commands: $COMMANDS"
  echo "- Claude deny-list: $DENY_LIST"
  if [ "$DENY_LIST" = on ] && [ -n "$DENY_SKIP" ]; then printf '%s' "$DENY_SKIP" | sed '/^$/d; s/^/  - rule switched OFF: /'; fi
  echo "- OpenSpec CLI install requested: $( [ "$WITH_OPENSPEC" = 1 ] && echo yes || echo no )"
  echo
  echo "Anything OFF above weakens a default. Each OFF item needs an ADR with *Risk accepted by* (guides/CONFIGURATION.md)."
} > "$PBDIR/INSTALL_SETTINGS.md"
echo "  rec    $PBDIR/INSTALL_SETTINGS.md"

# Doctor
echo; echo "Checks:"
check() { if eval "$2"; then echo "  [ok]   $1"; else echo "  [FAIL] $1"; fi; }
check "Library present" "[ -f '$PBDIR/AGENTS.md' ]"
if has_tool claude; then
  check "Claude CLAUDE.md imports playbook" "grep -qF '@~/.ai-playbook/AGENTS.md' '$CLAUDE/CLAUDE.md'"
  [ "$COMMANDS" = on ] && check "Claude commands installed" "[ \$(ls '$CLAUDE'/commands/ai-*.md 2>/dev/null | wc -l) -ge 10 ]"
  check "No per-prompt hook (rules load once per session)" "! grep -qF '$HOOKMARK' '$CLAUDE/settings.json' 2>/dev/null"
fi
[ "$CODEX_ON" = 1 ] && check "Codex AGENTS.md + prompts" "grep -q ai-playbook:start '$HOME/.codex/AGENTS.md' && [ \$(ls '$HOME'/.codex/prompts/ai-*.md | wc -l) -ge 10 ]"
[ "$GEMINI_ON" = 1 ] && check "Gemini GEMINI.md + commands" "grep -q ai-playbook:start '$HOME/.gemini/GEMINI.md' && [ \$(ls '$HOME'/.gemini/commands/ai-*.toml | wc -l) -ge 10 ]"
if command -v openspec >/dev/null 2>&1; then echo "  [info] OpenSpec CLI found: playbook CLI mode available (AGENTS.md §6)"
else echo "  [info] OpenSpec CLI not installed (optional; rerun with --with-openspec)"; fi
cat <<'EOF'

Done. Next:
  1. Close running AI sessions and start new ones. Rules load at session start. (A session you must keep: run /ai-sync.)
  2. In Claude Code, /memory should list ~/.claude/CLAUDE.md (the rules load once at session start; no per-prompt hook).
  3. In each repo:  /ai-init  (first time only; creates docs/ai + openspec)  then  /ai-resume  to continue work.
     Or just type what you want; the AI interviews you first, then plans, then builds.
  4. Switching tools (limit reached)? Open the other tool in the same repo and run ai-resume. State lives in docs/ai.
  Update later: git pull in the kit folder, then rerun this script.

EOF

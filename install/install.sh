#!/usr/bin/env bash
# OPTIONAL per-repository install: commits the playbook INTO a repo (for Cursor, Copilot, CI bots,
# chat-tool uploads, or teammates without the global install).
# Most developers only need install-global.sh, plus /ai-init in each repo.
#
# Usage:
#   ./install/install.sh /path/to/repo                                   # Cursor + Copilot (default)
#   ./install/install.sh /path/to/repo --tools cursor,copilot,claude,gemini
#   ./install/install.sh /path/to/repo --force                           # refresh managed files
#   ./install/install.sh /path/to/repo --with-ci                         # also add the enforced CI gates
set -euo pipefail

KIT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TARGET="${1:-}"; shift || true
TOOLS="cursor,copilot"; FORCE=0; WITH_CI=0
while [ $# -gt 0 ]; do
  case "$1" in
    --tools) TOOLS="$2"; shift 2 ;;
    --force) FORCE=1; shift ;;
    --with-ci) WITH_CI=1; shift ;;
    *) echo "Unknown option: $1"; exit 1 ;;
  esac
done
[ -n "$TARGET" ] && [ -d "$TARGET" ] || { echo "Usage: $0 /path/to/repo [--tools a,b] [--force] [--with-ci]"; exit 1; }
TARGET="$(cd "$TARGET" && pwd)"
has_tool() { case ",$TOOLS," in *",$1,"*) return 0 ;; *) return 1 ;; esac; }
expand() { sed 's#{{PB}}#docs/ai#g'; }

# write_file <relpath> <managed:0|1>  (content on stdin)
write_file() {
  local rel="$1" managed="$2" dest="$TARGET/$1"
  mkdir -p "$(dirname "$dest")"
  if [ -e "$dest" ] && ! { [ "$FORCE" = 1 ] && [ "$managed" = 1 ]; }; then cat >/dev/null; echo "  skip   $rel (exists)"; return; fi
  cat > "$dest"; echo "  write  $rel"
}
copy_kit() { expand < "$KIT/$1" | write_file "$2" "${3:-0}"; }

echo; echo "Installing AI Engineering Playbook into $TARGET"; echo

if [ -e "$TARGET/AGENTS.md" ] && [ "$FORCE" = 0 ]; then
  copy_kit core/AI_RULES.md AGENTS.playbook.md 1; echo "  NOTE   AGENTS.md exists. Merge AGENTS.playbook.md into it by hand."
else copy_kit core/AI_RULES.md AGENTS.md 1; fi

# Project memory (never overwritten)
copy_kit templates/PROJECT_BRIEF.md docs/ai/PROJECT_BRIEF.md
copy_kit templates/PROGRESS.md      docs/ai/PROGRESS.md
copy_kit templates/DECISIONS.md     docs/ai/DECISIONS.md
copy_kit templates/LEARNINGS.md     docs/ai/LEARNINGS.md
copy_kit templates/openspec/README.md openspec/README.md
copy_kit templates/pull_request_template.md .github/pull_request_template.md

# Library (managed)
copy_kit PLAYBOOK.md docs/ai/PLAYBOOK.md 1
for d in guides checklists templates prompts; do
  (cd "$KIT" && find "$d" -type f) | while read -r rel; do copy_kit "$rel" "docs/ai/$rel" 1; done
done

if has_tool claude; then
  if [ -e "$TARGET/CLAUDE.md" ]; then
    if grep -qE '^@AGENTS\.md[[:space:]]*$' "$TARGET/CLAUDE.md"; then echo "  skip   CLAUDE.md (already imports AGENTS.md)"
    else printf '\n\n## Team AI rules\n@AGENTS.md\n' >> "$TARGET/CLAUDE.md"; echo "  update CLAUDE.md (appended @AGENTS.md import)"; fi
  else copy_kit adapters/claude/CLAUDE.md CLAUDE.md; fi
  for p in "$KIT"/prompts/ai-*.md; do copy_kit "prompts/$(basename "$p")" ".claude/commands/$(basename "$p")" 1; done
  if [ -e "$TARGET/.claude/settings.json" ]; then
    echo "  NOTE   .claude/settings.json exists. Merge 'permissions.deny' from adapters/claude/settings.json by hand."
  else copy_kit adapters/claude/settings.json .claude/settings.json; fi
fi
if has_tool cursor; then
  cat "$KIT/adapters/cursor/header.mdc" "$KIT/core/AI_RULES.md" | expand | write_file .cursor/rules/playbook.mdc 1
fi
if has_tool copilot; then copy_kit core/AI_RULES.md .github/copilot-instructions.md 1; fi
if has_tool gemini; then copy_kit adapters/gemini/GEMINI.md GEMINI.md; fi

if [ "$WITH_CI" = 1 ]; then
  copy_kit templates/ci/github/workflows/ai-playbook-gates.yml .github/workflows/ai-playbook-gates.yml   # not managed: --force never overwrites a repo's adapted quality job
  copy_kit templates/ci/github/dependabot.yml .github/dependabot.yml
  copy_kit templates/ci/gitleaks.toml .gitleaks.toml
  echo "  NOTE   CI gates added. Adapt the quality job (or run ai-enforce), then set branch protection: docs/ai/guides/ENFORCEMENT.md section 3"
fi

echo; echo "Done. Commit:  git add AGENTS.md docs/ai openspec .github .cursor .claude .gitleaks.toml CLAUDE.md GEMINI.md"; echo

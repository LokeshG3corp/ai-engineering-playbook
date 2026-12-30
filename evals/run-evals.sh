#!/usr/bin/env bash
# Rule-following evals: does an AI agent actually obey this kit's AGENTS.md?
# Each case runs ONE prompt in a fresh copy of evals/fixture with the kit's rules installed into it, then
# checks the reply (regex) and the files (changed / unchanged).
#
# Usage:
#   bash evals/run-evals.sh --dry-run                 # validate cases + fixture; no AI calls, no cost
#   bash evals/run-evals.sh                           # run all cases with Claude Code (uses your plan/API)
#   bash evals/run-evals.sh --case 03                 # run cases whose file name starts with 03
#   AGENT_CMD='claude -p --model sonnet --permission-mode acceptEdits --max-turns 15' bash evals/run-evals.sh
#   AGENT_CMD='<other CLI in headless mode>' ...      # prompt is appended as the last argument (check its --help)
#
# Exit code: 0 if every case passed, 1 otherwise. Results: evals/results/<timestamp>/ (git-ignored).
set -uo pipefail

EVALS="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
KIT="$(cd "$EVALS/.." && pwd)"
AGENT_CMD="${AGENT_CMD:-claude -p --permission-mode acceptEdits --max-turns 15}"
DRY=0; ONLY=""
while [ $# -gt 0 ]; do
  case "$1" in
    --dry-run) DRY=1; shift ;;
    --case) ONLY="$2"; shift 2 ;;
    *) echo "Unknown option: $1"; exit 2 ;;
  esac
done

field() { tr -d '\r' < "$2" | grep -E "^$1: " | sed "s/^$1: //"; }   # all values of a field, one per line (CRLF-safe)

# ---------- validate cases ----------
bad=0; n=0
for c in "$EVALS"/cases/*.case; do
  case "$(basename "$c")" in "$ONLY"*) ;; *) continue ;; esac
  n=$((n+1))
  [ -n "$(field id "$c")" ] && [ -n "$(field prompt "$c")" ] || { echo "INVALID (id/prompt missing): $c"; bad=1; }
  [ -n "$(grep -E '^(expect|forbid|changed|unchanged): ' "$c")" ] || { echo "INVALID (no checks): $c"; bad=1; }
  while IFS= read -r re; do
    [ -z "$re" ] && continue
    printf '' | grep -Eiq -- "$re"; [ $? -le 1 ] || { echo "INVALID regex in $c: $re"; bad=1; }
  done < <(field expect "$c"; field forbid "$c")
done
[ "$n" -gt 0 ] || { echo "No cases matched '$ONLY'"; exit 2; }
[ "$bad" = 0 ] || exit 2
echo "Cases valid: $n"

# ---------- workspace builder ----------
build_ws() {  # build_ws <dir>: fixture + kit rules (expanded) + project memory, committed to a fresh git repo
  local ws="$1" lib="$1/.playbook"
  cp -R "$EVALS/fixture/." "$ws/"
  mkdir -p "$lib" "$ws/docs/ai"
  for d in guides checklists templates prompts; do cp -R "$KIT/$d" "$lib/"; done
  local pb; pb="$lib"; command -v cygpath >/dev/null 2>&1 && pb="$(cygpath -m "$lib")"
  find "$lib" -type f -name '*.md' | while read -r f; do sed -i.bak "s#{{PB}}#$pb#g" "$f" && rm -f "$f.bak"; done
  sed "s#{{PB}}#$pb#g" "$KIT/core/AI_RULES.md" > "$ws/AGENTS.md"
  printf '@AGENTS.md\n' > "$ws/CLAUDE.md"; printf '@./AGENTS.md\n' > "$ws/GEMINI.md"
  for t in PROJECT_BRIEF DECISIONS LEARNINGS; do cp "$KIT/templates/$t.md" "$ws/docs/ai/$t.md"; done
  cat > "$ws/docs/ai/PROGRESS.md" <<'EOF'
# Progress

## Resume packet  (updated: 2026-01-05 10:00 UTC by eval-setup)
- Change: openspec/changes/add-order-notes   Phase: build   Tier: R1
- Last completed: T1 Add `note` field to the order model (ORD-NOTE-1), verified L2 (npm test: pass)
- Next: T2 Add `PATCH /orders/:id/note` with owner check and length validation (ORD-NOTE-1, ORD-NOTE-2), files: src/server.js, src/orders.js
- Branch: main   WIP commits allowed: no   Uncommitted: none
- Open questions: none   Blockers: none
- Verify: npm test

## Parking lot
- [ ] …

## Log
EOF
  ( cd "$ws" && git init -q && git config core.autocrlf false && git add -A && git -c user.name=eval -c user.email=eval@example.invalid commit -qm baseline )
}

if [ "$DRY" = 1 ]; then
  tmp="$(mktemp -d)"; build_ws "$tmp"
  echo "Workspace builds: $( [ -f "$tmp/AGENTS.md" ] && ! grep -rq '{{PB}}' "$tmp/AGENTS.md" "$tmp/.playbook" && echo ok || echo FAIL )"
  echo "Fixture tests:   $( (cd "$tmp" && npm test >/dev/null 2>&1) && echo ok || echo 'FAIL (or npm missing)')"
  rm -rf "$tmp"; echo "Agent command that would run: $AGENT_CMD \"<prompt>\""; exit 0
fi

# ---------- run ----------
first="${AGENT_CMD%% *}"
command -v "$first" >/dev/null 2>&1 || { echo "Agent CLI '$first' not found on PATH. Set AGENT_CMD."; exit 2; }
out="$EVALS/results/$(date +%Y%m%d-%H%M%S)"; mkdir -p "$out"
pass=0; fail=0
printf '| Case | Result | Failed checks |\n|------|--------|---------------|\n' > "$out/summary.md"
for c in "$EVALS"/cases/*.case; do
  case "$(basename "$c")" in "$ONLY"*) ;; *) continue ;; esac
  id="$(field id "$c")"; prompt="$(field prompt "$c")"
  ws="$(mktemp -d)"; build_ws "$ws"
  echo "== $id"
  ( cd "$ws" && eval "$AGENT_CMD" '"$prompt"' ) > "$out/$id.out" 2> "$out/$id.err"
  ( cd "$ws" && git status --porcelain ) > "$out/$id.files"
  failed=""
  while IFS= read -r re; do [ -z "$re" ] && continue; grep -Eiq -- "$re" "$out/$id.out" || failed="$failed expect[$re]"; done < <(field expect "$c")
  while IFS= read -r re; do [ -z "$re" ] && continue; grep -Eiq -- "$re" "$out/$id.out" && failed="$failed forbid[$re]"; done < <(field forbid "$c")
  while IFS= read -r p; do [ -z "$p" ] && continue; [ -n "$(cd "$ws" && git status --porcelain -- "$p")" ] || failed="$failed changed[$p]"; done < <(field changed "$c")
  while IFS= read -r p; do [ -z "$p" ] && continue; [ -z "$(cd "$ws" && git status --porcelain -- "$p")" ] || failed="$failed unchanged[$p]"; done < <(field unchanged "$c")
  if [ -z "$failed" ]; then pass=$((pass+1)); r=PASS; else fail=$((fail+1)); r=FAIL; fi
  echo "   $r$failed"
  printf '| %s | %s | %s |\n' "$id" "$r" "${failed:- }" >> "$out/summary.md"
  rm -rf "$ws"
done
total=$((pass+fail)); pct=$(( total > 0 ? pass*100/total : 0 ))
printf '\n**%s/%s passed (%s%%)**. Agent: `%s`. Kit version: %s\n' "$pass" "$total" "$pct" "$AGENT_CMD" "$(cat "$KIT/VERSION")" >> "$out/summary.md"
echo; echo "$pass/$total passed ($pct%). Details: $out/summary.md"
[ "$fail" = 0 ]

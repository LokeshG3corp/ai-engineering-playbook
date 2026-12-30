#!/usr/bin/env bash
# Collects the git-derivable pilot metrics for one repo and prints a Markdown block for SCORECARD.md.
# Usage: bash pilot/collect-metrics.sh [--repo PATH] [--since YYYY-MM-DD] [--until YYYY-MM-DD]
# PR review times, Actions results and AI spend come from GitHub and the AI vendor console (PILOT_PLAN.md §3).
set -euo pipefail
REPO="."; SINCE="$(date -d '-7 days' +%F 2>/dev/null || date -v-7d +%F)"; UNTIL="$(date +%F)"
while [ $# -gt 0 ]; do
  case "$1" in
    --repo) REPO="$2"; shift 2 ;;
    --since) SINCE="$2"; shift 2 ;;
    --until) UNTIL="$2"; shift 2 ;;
    *) echo "Unknown option: $1"; exit 2 ;;
  esac
done
cd "$REPO"
git rev-parse --is-inside-work-tree >/dev/null 2>&1 || { echo "Not a git repo: $REPO"; exit 2; }
range=(--since="$SINCE 00:00" --until="$UNTIL 23:59")

count() { git log "${range[@]}" --no-merges --format='%s' | grep -Eic "$1" || true; }
commits="$(git log "${range[@]}" --no-merges --format='%h' | wc -l | tr -d ' ')"
merges="$(git log "${range[@]}" --merges --format='%h' | wc -l | tr -d ' ')"
feats="$(count '^feat(\(|:|!)')"; fixes="$(count '^fix(\(|:|!)')"; reverts="$(count '^revert')"; wips="$(count '^wip\(')"
stat="$(git log "${range[@]}" --no-merges --shortstat --format='' | awk '{a+=$4; d+=$6} END {printf "+%d / -%d", a, d}')"

adr_total=0; adr_prop=0; adr_new=0
if [ -f docs/ai/DECISIONS.md ]; then
  adr_total="$(grep -Ec '^## ADR-[0-9]+' docs/ai/DECISIONS.md || true)"
  adr_prop="$(grep -Eic '^\| *ADR-[0-9]+ *\|.*\| *proposed *\|' docs/ai/DECISIONS.md || true)"
  adr_new="$(git log "${range[@]}" -p --format='' -- docs/ai/DECISIONS.md | grep -Ec '^\+## ADR-[0-9]+' || true)"
fi
les_total=0; les_new=0
if [ -f docs/ai/LEARNINGS.md ]; then
  les_total="$(grep -Ec '^### L-[0-9]+' docs/ai/LEARNINGS.md || true)"
  les_new="$(git log "${range[@]}" -p --format='' -- docs/ai/LEARNINGS.md | grep -Ec '^\+### L-[0-9]+' || true)"
fi
active=0; archived=0
[ -d openspec/changes ] && active="$(find openspec/changes -mindepth 1 -maxdepth 1 -type d ! -name archive | wc -l | tr -d ' ')"
[ -d openspec/changes/archive ] && archived="$(find openspec/changes/archive -mindepth 1 -maxdepth 1 -type d | awk -F/ -v s="$SINCE" -v u="$UNTIL" '{d=substr($NF,1,10); if (d>=s && d<=u) n++} END {print n+0}')"
resume="missing"
if [ -f docs/ai/PROGRESS.md ]; then
  resume="$( { grep -Eo 'Resume packet +\(updated: [0-9-]+' docs/ai/PROGRESS.md || true; } | { grep -Eo '[0-9]{4}-[0-9]{2}-[0-9]{2}' || true; } | head -1)"
  [ -n "$resume" ] || resume="never updated"
fi

cat <<EOF
### Git metrics: $(basename "$(pwd)") · $SINCE → $UNTIL
| Metric | Value |
|--------|-------|
| Commits (non-merge) / merges | $commits / $merges |
| feat / fix / revert / wip commits | $feats / $fixes / $reverts / $wips |
| Lines changed | $stat |
| M10 ADRs: new in period / total / still proposed | $adr_new / $adr_total / $adr_prop |
| M10 Lessons: new in period / total | $les_new / $les_total |
| Changes archived in period / active now | $archived / $active |
| Resume packet last updated | $resume |

_Fill in from GitHub and the vendor console: M2/M3 (Actions gate failures, findings), M4/M6 (PR times), M5 (review rounds), M7 (AI spend)._
EOF

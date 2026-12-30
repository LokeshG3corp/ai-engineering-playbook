# Pilot Plan: prove (or disprove) the playbook with your own numbers

> **Goal:** decide, with evidence, whether to roll the playbook out team-wide, and what to tune first.
> **Length:** 2–4 weeks · **Scope:** 1–2 product repos · **People:** 2–3 engineers (mix of senior and mid) + 1 reviewer.

## 1. Before you start (day 0)
1. **Baseline:** in the pilot repos, record the previous 4 weeks (same metrics as §3). Use `bash pilot/collect-metrics.sh --since <date-4-weeks-ago> --until <today>` plus the GitHub/vendor numbers below.
2. **Install:**
   - every pilot engineer runs the global install (or the per-repo install for the pilot repos only)
   - run `ai-init` in each pilot repo
   - run `ai-enforce` in each pilot repo and set branch protection (`guides/ENFORCEMENT.md` §3)
3. **Rules check:** run `bash evals/run-evals.sh` once with the team's default model, and save `summary.md` as evidence (bar: ≥14/15, no security-case failures).
4. **Agree the decision criteria (§4) up front,** so the result can't be argued after the fact.

## 2. During the pilot
- Work on **real backlog items** of mixed tiers (aim for at least 2 R2 changes).
- **Weekly (15 minutes):**
  - run `collect-metrics.sh` for the week and fill in `SCORECARD.md`
  - ask each engineer: *"What slowed you down? What did it catch?"*
  - run `ai-retro` per repo
- Tuning is allowed (risk-tier triggers, question count, routing) but **must be logged** in the scorecard's change log, because it affects comparisons.

## 3. Metrics
| # | Metric | How to measure | Source |
|---|--------|----------------|--------|
| M1 | **Escaped defects:** bugs found after merge that trace to a pilot PR | Count `fix:` PRs/commits referencing earlier pilot work + bug tickets | Tracker + `collect-metrics.sh` |
| M2 | **Security findings blocked before merge** | Failed gate runs (secrets/SAST/dependencies) that were then fixed | GitHub Actions history |
| M3 | **Security findings after merge** | Findings from audits, scanners on main, or the AI security review that reached main | Actions + `ai-secaudit` |
| M4 | **Review time:** PR opened → approved | Median per PR | GitHub PR list (or `gh pr list --json`) |
| M5 | **Rework:** PRs needing more than 2 review rounds; reverts | Count | GitHub + `collect-metrics.sh` (reverts) |
| M6 | **Lead time** for R1 changes: first commit → merged | Median | GitHub |
| M7 | **AI spend per merged PR** | Vendor console spend ÷ merged PRs (Claude Code: `/cost` on API billing, or the admin usage page) | Vendor console |
| M8 | **Process overhead:** minutes spent answering discovery questions and approvals | Engineers' estimate, weekly | Survey |
| M9 | **Rule compliance** | Eval suite score (start, end) + "Intake line present" spot checks | `evals/` |
| M10 | **Memory health:** ADRs recorded, lessons captured/promoted, resume packets current | Counts | `collect-metrics.sh` |
| M11 | **Developer sentiment** (1–5): "would you keep using it?" | Survey, end of pilot | Survey |

## 4. Decision criteria (agree before day 1; adjust the numbers to your context)
**Go (roll out team-wide)** if, compared with the baseline:
- no increase in escaped defects (M1), **and** at least one real security issue blocked pre-merge (M2), or zero security findings after merge (M3)
- R1 lead time (M6) up by **no more than ~20%**, with R0 unchanged
- AI spend per merged PR (M7) within the budget you set
- eval suite ≥ 14/15, and sentiment ≥ 3.5/5

**Tune, then extend the pilot** if quality improved but overhead (M6/M8) is too high: loosen R1 triggers, cut the question rounds, or route more work to the balanced model.

**Stop or rethink** if escaped defects rose, or engineers routinely bypass the process.

## 5. Report (end of pilot, 1 page)
Baseline vs pilot for M1–M11 · what it caught (2–3 concrete examples) · what slowed people down · tuning applied · cost · recommendation (go / tune / stop) · rollout plan.

---
description: Self-improvement retro. Consolidate lessons, measure, and propose promotions to project rules and the team playbook
argument-hint: [change-id or "week"]
---
Run a retro for: $ARGUMENTS
(If that is empty, cover everything since the last retro in `docs/ai/LEARNINGS.md`.)

Follow `{{PB}}/guides/CONTINUITY_AND_LEARNING.md` Part B. Create `docs/ai/LEARNINGS.md` from `{{PB}}/templates/LEARNINGS.md` if it's missing.

1. **Gather evidence:** the change's Clarifications (especially questions asked *after* approval), tasks.md notes and gap tasks, ADRs, the PROGRESS log, review findings, failed runs, and git history for the period.
2. **Metrics:** rework events · post-approval questions · review defects · drift events · stop conditions · verification reached versus the tier minimum.
3. **Capture** any lessons that were missed during the work (each with trigger, rule and evidence).
4. **Consolidate:** merge duplicates (sum the hits); retire lessons that are stale or contradict accepted ADRs (with a reason); refresh the *Active rules* table.
5. **Propose promotions** (don't apply them):
   - project rules (hits ≥ 2 or high impact) → exact text for `PROJECT_BRIEF.md → Project rules for AI`
   - team-wide rules → a `P-NNN` entry in `docs/ai/PLAYBOOK_PROPOSALS.md` (from `{{PB}}/templates/PLAYBOOK_PROPOSALS.md`), with the target kit file, exact text, evidence and expected effect
6. **Guardrail check:** no proposal may relax AGENTS.md §0, the security rules or the gates.
7. Append the retro block to LEARNINGS → `## Retros`. Show me the metrics, the new or updated lessons, and the proposed promotions, and wait for my approval.
   - On approval: apply the project-rule promotions and set those lessons to `Status: promoted`.
   - Team proposals stay for a human to PR into the kit.

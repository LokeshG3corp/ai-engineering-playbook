---
description: Product-level launch audit against the production baseline (security, data, reliability, observability, delivery, privacy, ops, cost). Read-only; gaps become proposed changes
argument-hint: [stage: prototype|beta|GA; blank = the Stage in the brief]
---
Run a launch-readiness audit of the whole product. Stage: $ARGUMENTS
(If that is empty, use **Stage** from `docs/ai/PROJECT_BRIEF.md` §5; if that is missing, ask me.)

Do not change application code. You may write only the report and the proposed changes listed in step 5.

1. Read the brief (including *Playbook settings*), `DECISIONS.md` (accepted risks), `PROGRESS.md`, `openspec/specs/`, CI workflows, deploy config, infra code and docs. Never read `.env*`, keys or credential files; use example files and names only.
2. Walk **every row** of `{{PB}}/guides/PRODUCTION_BASELINE.md` for this stage. For each: ✅ with evidence (file, command output, link) · ❌ gap with the risk · ➖ N/A with the reason · ⚠️ accepted (cite the ADR and check it hasn't expired) · ❓ unknown, with the exact question for a human. Run read-only commands where they give evidence (tests, `npm audit`, header checks on a local run); quote the output.
3. Also list non-default *Playbook settings*, CI gates switched off (`AI_GATE_*` variables, if visible) and suppressions (`.gitleaks.toml` allowlists, `nosemgrep`, `osv-scanner.toml`), each with its ADR or "no ADR".
4. Report: the ⛔ blockers for the stage first, then the other gaps grouped by area, then a one-line verdict: **Launch-ready / Ready with follow-ups / Not ready**.
5. For the gaps, propose a prioritised roadmap: one OpenSpec change per coherent gap (`add-backups-and-restore-test`, `fix-admin-mfa`…), each with its risk tier and the baseline rows it closes. Create the `proposal.md` stubs only if I agree; then add them to the PROGRESS parking lot.
6. Record the audit date, stage and verdict in `PROGRESS.md`. No ADRs unless I accept a risk; then write it with *Risk accepted by* and a review date.

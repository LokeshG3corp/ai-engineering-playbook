---
description: Release-readiness assessment (14 lenses + security + scenario traceability). Read-only
argument-hint: [change-id, feature or path; blank = current branch]
---
Run a production-readiness assessment for: $ARGUMENTS
(If that is empty, assess the current branch's changes.)

Do not change code. Report only.

1. Read the relevant code, the change in `openspec/changes/`, and the related ADRs.
2. **Traceability:** a table of requirement/scenario → test → result. Any scenario without a passing test is a blocker.
3. Go through EVERY section of `{{PB}}/checklists/PRODUCTION_READINESS.md`, plus `{{PB}}/checklists/SECURITY_REVIEW.md` for R2+. For each item:
   - ✅ pass, with evidence
   - ❌ fail, with the risk and a fix
   - ➖ N/A, with the reason
   - ❓ unknown, with what's needed
4. Summarise: ⛔ blockers first, then the top 5 risks.
5. List non-default *Playbook settings*, CI gate opt-outs and suppressions without a valid ADR (`{{PB}}/guides/CONFIGURATION.md` §6); each one is at least a follow-up.
6. Verdict: **Ready / Ready with follow-ups / Not ready**. (For the whole product rather than one change, use `ai-launchcheck`.)

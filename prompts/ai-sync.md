---
description: Bring an already-running or old session under the playbook, and review the work done before the rules were loaded
argument-hint: [optional: since <date|commit>, or files to review]
---
Load the AI Engineering Playbook into this session and catch up. $ARGUMENTS

1. **Load the rules:** read `{{PB}}/AGENTS.md` (or `AGENTS.md` in this repo) in full and apply it for the rest of the session. Then read `docs/ai/PROGRESS.md` (resume packet), `docs/ai/PROJECT_BRIEF.md` (including *Playbook settings*), the `docs/ai/DECISIONS.md` index and the active lessons in `docs/ai/LEARNINGS.md`. If `docs/ai/` is missing, say so and recommend `ai-init`; don't bootstrap without asking.
2. **Find the unreviewed work:** everything changed in this session before now, plus `git status`, `git diff`, and the commits since the date or commit given above (if none was given, ask, or use the commits since `docs/ai/` was added). List the files, any new dependencies and any decisions made.
3. **Review it against the rules** (read-only; don't fix anything yet), using `{{PB}}/checklists/CODE_REVIEW.md` and, for auth, money, personal data, uploads or infra, `{{PB}}/checklists/SECURITY_REVIEW.md`:
   - missing authentication, object-level authorization or server-side validation
   - missing or weakened tests; behaviour with no spec scenario
   - new dependencies without an ADR; undocumented decisions; scope creep beyond the request
   - secrets or personal data in code or logs
4. **Record:** decisions found → `proposed` ADRs; mistakes → lessons (`L-NNN`); findings → Parking lot (🔴 for security, with severity); update the resume packet.
5. **Report:** the intake line, what you loaded, the findings by severity, the ADRs and lessons recorded, and a recommended next step: the `fix-…` changes to open, or a fresh-session `ai-review` for independence. Say plainly that restarting the session is the more reliable way to load the rules.

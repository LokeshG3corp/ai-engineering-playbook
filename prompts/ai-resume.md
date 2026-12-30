---
description: Resume work in progress, from any model or tool (e.g. after a usage limit or switching Claude ↔ GPT ↔ Gemini). Rebuilds a spec if the work has none
argument-hint: [optional: what you were working on]
---
Resume work in this repository. $ARGUMENTS

Follow `{{PB}}/guides/CONTINUITY_AND_LEARNING.md` Part A.

1. If `docs/ai/` is missing, run the bootstrap from `{{PB}}/prompts/ai-init.md` first (memory files only).
2. **Read the state (read only):**
   - the `docs/ai/PROGRESS.md` **Resume packet** + the last log entry
   - the active change in `openspec/changes/<id>/` (proposal, Clarifications, deltas, design, tasks)
   - the `DECISIONS.md` index, the active rules in `LEARNINGS.md`
   - `git status`, the branch, `git log --oneline -15`, and the diff against the default branch
   - OpenSpec CLI present? You may also use `openspec list` / `openspec show <id>`
3. **Re-verify the last completed task:** run its tests. If they fail, report that first, and don't build on top of it.
4. **Reconcile:** do the ticked tasks match the code and commits? Flag any mismatch. Is the resume packet stale (the code is ahead of it)? Rebuild it from the evidence.
5. **No change folder** for the in-progress work → draft a **retro-change** in `openspec/changes/<id>/` from the branch diff, commits and my description:
   - mark inferred items `(inferred — confirm)`
   - tick tasks only when the code and tests prove them
   - record the visible decisions as `proposed` ADRs
6. Present:
   - the `Intake:` line
   - where things stand (done / in progress / not started)
   - problems found
   - inferred items to confirm
   - **the single next step**
   - a takeover note if the previous tool or model was different
7. Update the resume packet and add a log line. Wait for my go-ahead before writing code.

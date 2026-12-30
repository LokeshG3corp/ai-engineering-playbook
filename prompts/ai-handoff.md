---
description: End the session cleanly. Sync the change, decisions, lessons and the resume packet so any model or teammate can continue
---
We are ending this session. $ARGUMENTS

1. Summarise what was done, with the verification level (L0–L5) of each item.
2. **Change sync:** tick the verified tasks in `tasks.md`; update the proposal or tasks status; note any deviations.
3. **Decisions:** every decision from this session is in `docs/ai/DECISIONS.md` (index updated). List the ADRs still `proposed`.
4. **Lessons:** capture anything learned this session in `docs/ai/LEARNINGS.md` (corrections, failures, gotchas).
5. **Resume packet + log** in `docs/ai/PROGRESS.md` (AGENTS.md §9, §19), including the tool/model used, so a *different* model can resume.
6. If WIP commits are allowed: commit the checkpoint on the feature branch.
7. Check that no debug code, `.only`/`.skip`, console logs, temp files, test credentials or secrets are left behind.
8. Show me the resume packet, the proposed ADRs and the new lessons.

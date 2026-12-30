---
description: Pause and check whether the work has drifted from the approved change
---
Pause all work and run a drift check. $ARGUMENTS

1. Re-read the active change (proposal, deltas, design, tasks) and the non-goals in PROJECT_BRIEF.
2. List every change made so far (`git status`, `git diff --stat`, plus any other actions).
3. Classify each one:
   - ✅ serves `T#` / `[ID]`
   - ⚠️ a necessary supporting change (explain why)
   - ❌ drift
4. For each ❌: propose a revert, and a Parking lot entry.
5. **Spec conformance:** does the code match the deltas and design? Are there unrecorded decisions (→ ADRs) or unticked tasks that are actually done? Is the resume packet current?
6. Re-check the risk tier. Capture a lesson if drift happened (AGENTS.md §8).
7. Restate **Goal / Done / Remaining / Next single step**, and wait for my confirmation.

Also list any non-default *Playbook settings* (brief §11), CI gate opt-outs or suppressions that have no ADR, or whose ADR review date has passed (`{{PB}}/guides/CONFIGURATION.md` §6).

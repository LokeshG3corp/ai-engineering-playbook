---
description: SDD phase 6. Implement the approved change phase by phase, story by story, task by task, with checkpoints after every task
argument-hint: [change-id] [optional task range, e.g. "T3-T5"]
---
Build the change: $ARGUMENTS
(If no change ID is given, use the change in the PROGRESS resume packet and continue with the next unticked task.)

Follow `{{PB}}/guides/SDD.md` §3.6 and `{{PB}}/guides/CLEAN_CODE.md`. Preconditions: the change is approved (R1: the proposal; R2: proposal, design and tasks) and, for R2, `ai-analyze` found no CRITICAL issues. If they aren't met, stop and say so. If the OpenSpec CLI apply skill is available you may use it, but every rule below still applies.

**Once per change:** if PROGRESS says `WIP commits allowed: not asked`, ask me, and record the answer.

For each task, in phase order (P1 story first):
1. Print **`T<n> → [IDs]`**.
2. Write or adjust the failing test first, named with the requirement ID.
3. Implement the minimum, following CLEAN_CODE and the existing conventions. Security non-negotiables apply on every task.
4. Verify: the task's tests, then the affected suite. If the same approach fails twice → STOP, report, and capture a lesson.
5. Tick `[x]` in tasks.md and update the coverage table and the progress count.
6. Record ADRs for decisions taken, and **lessons** for mistakes or corrections (AGENTS.md §8).
7. **Checkpoint** (AGENTS.md §9): update the resume packet; make a WIP commit if allowed.
8. Spec sync: a small deviation → update the deltas/design and add an ADR; a change to behaviour or scope → STOP and ask.

At the end of each story phase: run its **independent test** (the story works and can be demoed alone) and report it.

When all tasks are done: run full verification (lint, types, tests, build, security scans), then hand over to `ai-verify`. Report in the AGENTS.md §18 format.

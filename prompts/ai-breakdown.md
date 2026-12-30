---
description: SDD phase 4. Break the change into phased, story-sliced, parallel-marked, traceable tasks. No code
argument-hint: [change-id]
---
Create the task plan for: $ARGUMENTS
(If no change ID is given, use the change in the PROGRESS resume packet.)

Follow `{{PB}}/guides/SDD.md` §3.4. Do NOT write application code. R2 needs an approved design first.

1. Re-read the proposal (stories and priorities), the deltas, and the design.
2. Write `openspec/changes/<id>/tasks.md` from `{{PB}}/templates/openspec/tasks.md`:
   - phases: Setup → Foundational → **one phase per story in priority order (P1 = MVP)**, each with its independent test and a checkpoint → Polish
   - each task: `T<n>`, `[P]` if parallelisable, `[US#]`, requirement IDs, files, a named test
   - tests before the implementation in each story; ≤ ~200 lines of diff per task
   - include migrations, contract tests, `.env.example`, flags, docs and cleanup where needed
   - **coverage table:** every requirement → tasks → tests. No orphan requirements and no orphan tasks
3. If the OpenSpec CLI created a tasks.md, restructure it to this standard (keep any task numbering the CLI relies on, if its `--help` says so).
4. Update the resume packet. ⛔ Stop and show the phases, the task count and the coverage table.
   - On approval: `Status: approved`.
   - Next step: `ai-analyze`.

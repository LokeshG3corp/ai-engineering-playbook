---
description: Record (or evaluate, then record) a technical decision as an ADR in docs/ai/DECISIONS.md
argument-hint: <the decision, or the question to decide>
---
Decision: $ARGUMENTS

1. Read `docs/ai/DECISIONS.md` (create it from `{{PB}}/templates/DECISIONS.md` if it's missing). Check for related or conflicting ADRs and active learnings.
2. **A decision was stated** → record it.
   **A question was asked** → evaluate 2–3 options (pros, cons, fit; `{{PB}}/guides/DECISION_FRAMEWORK.md`), recommend one, and wait for my choice.
3. Write the ADR with the next number: Context, Decision, Alternatives, Consequences, Source, `Decided by: <me>`, `Status: accepted` (or `proposed`). Superseding an earlier ADR → change only the old one's status line.
4. Update the index.
5. If an active change is affected, update its design (Research & decisions) and flag the tasks that need to change.
6. Show me the ADR.

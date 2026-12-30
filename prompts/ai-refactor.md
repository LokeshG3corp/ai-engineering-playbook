---
description: Behaviour-preserving refactor with a safety net of tests and the clean-code guide
argument-hint: <what to refactor and why>
---
Refactor: $ARGUMENTS

Print the `Intake:` line (type=refactor). **No behaviour change**, so no spec delta. Apply `{{PB}}/guides/CLEAN_CODE.md`.

1. State the goal and the exact scope.
2. **Safety net:** identify the covering tests. If coverage is weak, add characterization tests first, in a separate commit.
3. Plan small, mechanical steps, naming the code smells (CLEAN_CODE §10). Wait for approval if it touches more than 3 files or any R2 area.
4. After each step: the tests pass **unchanged**. Checkpoint the resume packet.
5. Don't change public APIs, response shapes, the schema, error messages or logging semantics unless that's in scope.
6. An ADR if a convention or structure changes; a lesson if something surprising came up.
7. Report: before/after, evidence the tests are unchanged and green, the ADRs. Behaviour you preserved even though it looks wrong goes to the Parking lot.

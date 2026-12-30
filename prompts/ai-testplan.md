---
description: Risk-based test plan mapped to requirement scenarios, using named test-design techniques
argument-hint: <feature, change-id or module>
---
Create a test plan for: $ARGUMENTS

Load `{{PB}}/guides/TESTING_GUIDE.md`. Print the `Intake:` line (type=test). Don't write tests yet.

1. Read the code, the requirements and scenarios (in `openspec/specs/` and any active change), and the threat model. Note the existing test framework and conventions.
2. Rank the risks (money, auth/authz, data writes, state machines, recently buggy areas, complex branching).
3. Build the plan table (TESTING_GUIDE §10): for every scenario, cover happy, boundary, invalid and abuse cases; name the **technique**, the **layer** and the **requirement ID**.
4. Add the non-functional cases that apply (performance, a11y, resilience, security, migration).
5. Note the test data, the gaps in existing tests, scenarios with no test today, and the exit criteria.
6. Save the plan in the change folder as `test-plan.md` (or show it inline). Wait for approval.

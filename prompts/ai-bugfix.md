---
description: Disciplined bug fix. Reproduce, root cause, spec scenario fix, regression test, minimal fix, lesson
argument-hint: <bug description + repro steps + expected vs actual>
---
Fix this bug: $ARGUMENTS

Print the `Intake:` line (type=bugfix). Then, strictly in this order:
1. **Reproduce:** the smallest failing test at the lowest layer (`{{PB}}/guides/TESTING_GUIDE.md` §5). Can't reproduce it? STOP and report what you tried.
2. **Root cause,** with file:line.
3. **Security angle:** exploitable? → tier R2, severity per `{{PB}}/guides/SECURITY_GUIDE.md` §16; tell me now.
4. **Spec:** find the capability in `openspec/specs/`.
   - The code is wrong against the spec → the fix needs no spec change (record the change as `fix-<id>` with tasks only).
   - The spec is missing or wrong → create `openspec/changes/fix-<id>/` with a **MODIFIED** (or ADDED) requirement that contains the scenario describing the correct behaviour, plus tasks.md.
5. **Blast radius:** the same pattern elsewhere? List it; fix only what's in scope.
6. Plan the minimal fix. Wait for approval if it's R2+ or touches more than 3 files.
7. **Fix:** the test goes green; no test weakened; ADR if a decision was involved.
8. **Verify:** full suite, lint, build. Checkpoint the resume packet.
9. **Lesson:** if the bug came from an earlier AI change, or from a gotcha, capture it (AGENTS.md §8).
10. Report (§18 format), with the root cause in one sentence. Archive the fix change after merge (`ai-archive`).

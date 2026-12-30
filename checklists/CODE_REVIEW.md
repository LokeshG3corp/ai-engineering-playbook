# Code Review Checklist (for AI-generated or AI-assisted code)

> The human reviewer owns the merge. AI-written code gets the **same or stricter** review than human-written code.

## Spec & decisions
- [ ] The change implements an **approved OpenSpec change** (`openspec/changes/<id>/`), or is R0
- [ ] Delta specs use SHALL requirements `[CAP-n]` with GIVEN/WHEN/THEN scenarios (incl. abuse); `ai-analyze` has no open CRITICAL findings
- [ ] Every change traces to a task `T#` / requirement `[CAP-n]`; every scenario has a passing test named with its ID
- [ ] Active lessons in `docs/ai/LEARNINGS.md` respected; the resume packet in `PROGRESS.md` is current
- [ ] Code and spec agree (any deviations are recorded in the spec and as ADRs)
- [ ] Decisions made in the code are recorded in `docs/ai/DECISIONS.md`; `proposed` ADRs reviewed by a human

## Scope & intent
- [ ] The PR does what the task says, and **only** that (no drive-by refactors or unrelated files)
- [ ] The PR description lists ACs and how each was verified
- [ ] Diff size is reviewable (ideally < 400 lines; otherwise split it)

## Hallucination & fabrication check
- [ ] Every imported package exists and is already a dependency, or was approved
- [ ] Every API/function/method called actually exists, with the signature used
- [ ] Config keys, env vars, CLI flags and URLs are real
- [ ] No fake data, mocked returns or placeholder logic in production paths

## Correctness
- [ ] Logic read line by line and understood. **If you can't explain it, don't merge it**
- [ ] Error paths handled, not swallowed
- [ ] Edge cases covered (see PRODUCTION_READINESS §1)

## Tests
- [ ] Tests assert real behaviour (not just "does not throw")
- [ ] Tests were not weakened, skipped or deleted to get green
- [ ] CI is green

## Security
- [ ] AuthZ on every new endpoint
- [ ] Input validation, parameterised queries, output encoding
- [ ] No secrets or PII in code/logs

## Fit
- [ ] Matches codebase conventions and architecture decisions (DECISIONS.md)
- [ ] No new dependencies or patterns without an agreed reason
- [ ] Readable by the next human who has to maintain it

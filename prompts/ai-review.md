---
description: Strict staff-engineer and security review of changes or a PR, including spec conformance. Read-only
argument-hint: [branch, PR or path; blank = current changes]
---
Act as a strict staff engineer and application security reviewer. Target: $ARGUMENTS
(If that is empty, review the uncommitted changes plus the commits on this branch that are not on main.)

Do not modify any files.

1. Read the related change in `openspec/changes/` (proposal, deltas, design, tasks), the `docs/ai/DECISIONS.md` index and the active learnings.
2. Read the full diff and the code it depends on.
3. Check against `{{PB}}/checklists/CODE_REVIEW.md`, `{{PB}}/checklists/SECURITY_REVIEW.md` and `{{PB}}/guides/CLEAN_CODE.md` §11.
4. **Spec conformance:**
   - does every change trace to a task and requirement?
   - does every scenario have a passing test?
   - does the code match the design?
   - are there decisions without ADRs?
   - are there violated learnings?
5. **Hunt for:**
   - scope creep; hallucinated APIs, packages or config
   - missing authn or object/function-level authz; mass assignment; tenant leaks
   - injection, XSS, SSRF, path traversal, secrets
   - race conditions, missing idempotency, trusted client values
   - unhandled errors, missing timeouts, missing UX states
   - weak or weakened tests
6. Findings, most severe first:
   | Severity (critical/high/medium/low/nit) | File:line | Problem | Failure/exploit scenario | Fix |
7. Verdict: **Approve / Approve with fixes / Request changes**. Suggest lessons for any recurring issue types.

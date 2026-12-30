---
description: Converge code with spec. Every requirement and scenario is traced to code and a passing test; gaps become tasks
argument-hint: [change-id]
---
Verify the change: $ARGUMENTS
(If no change ID is given, use the change in the PROGRESS resume packet.)

Follow `{{PB}}/guides/SDD.md` §3.7. If the OpenSpec CLI verify skill is available you may run it too, but this checklist still applies.

1. **Traceability matrix:** for every requirement and scenario in the deltas:

   | ID | Scenario | Code (file:line) | Test | Result | Status |

   Statuses: **Converged** · **Gap** (missing or partial) · **Extra** (code behaviour not in the spec).
2. **Run** the tests and record the real output (verification level per scenario).
3. **Gaps:** append new tasks to `tasks.md` (append-only, `T<n> [gap]`). Don't silently fix untracked behaviour.
4. **Extras:** propose removing them, or adding them to the spec (that needs approval).
5. Run the quickstart validation scenarios from design.md where possible (L4).
6. Self-review: `{{PB}}/checklists/PRODUCTION_READINESS.md`, plus `{{PB}}/checklists/SECURITY_REVIEW.md` for R2+.
7. Result:
   - **Converged** (all scenarios pass at or above the tier minimum) → ready for PR/merge, then `ai-archive`
   - **Not converged** → list the gaps, and continue with `ai-build`

   Update the resume packet.

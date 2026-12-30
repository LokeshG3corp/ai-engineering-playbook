# Tasks: <change-id>

- **Status:** draft | approved | in-progress | done   **Progress:** 0 / N   **Updated:** YYYY-MM-DD
> `[P]` = parallelisable (different files, no dependency) · `[US#]` = story · each task cites requirement IDs and names its test.
> Tests are written before the implementation in each story. Diffs ≤ ~200 lines. Tick `[x]` only once verified, then update the resume packet.

## Phase 1: Setup
- [ ] T1 <task> — files: …

## Phase 2: Foundational (blocks all stories)
- [ ] T2 [P] <task> — [CAP-n] — test: "<CAP-n …>"

## Phase 3: US1 (P1, MVP). Independent test: <how to demo US1 alone>
- [ ] T3 [US1] Write failing tests for [CAP-n] scenarios
- [ ] T4 [US1] <implement> — [CAP-n] — files: …
- [ ] T5 [US1] [P] <task> — [CAP-m]
- **Checkpoint:** US1 works and can be demoed on its own

## Phase 4: US2 (P2). Independent test: <…>
- [ ] T6 [US2] …

## Phase N: Polish
- [ ] Tn Docs, observability, `.env.example`, feature flag, cleanup

## Coverage
| Requirement | Tasks | Test(s) | Status |
|-------------|-------|---------|--------|
| [CAP-n] | T3, T4 | "<CAP-n …>" | ☐ |

## Notes & deviations
<Changes from the design during the build, each with an ADR link if it was a decision.>

## Approval
- [ ] Approved by <name> on YYYY-MM-DD

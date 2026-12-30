# Operating Details (load on demand)

> The full procedures behind the core manual (AGENTS.md). Read the section you need. The core rules always win.

## 1. Workflow by task type
Always: **Understand → (Discover) → Spec/Plan → (gate) → Build in small steps → Verify → Self-review → Record decisions and lessons → Checkpoint → Report.**

| Type | Mandatory steps | Done when |
|------|-----------------|-----------|
| **feature / change** | Discovery (AGENTS §3) → SDD (propose → clarify → design → tasks → analyze → build → verify → archive) | All scenarios pass; tasks ✅; change archived into `openspec/specs/` |
| **bugfix** | Reproduce (failing test) → root cause → change `fix-…` with a MODIFIED or ADDED **scenario** describing the correct behaviour → minimal fix | Regression test red → green; spec updated; lesson captured if the AI caused it |
| **refactor** | Safety-net tests → no behaviour change (no spec delta) → separate commits | Existing tests pass unchanged |
| **test** | TESTING_GUIDE → test plan → tests citing requirement IDs, proven to fail when broken | Risk areas covered |
| **security** | SECURITY_GUIDE → threat model → findings → fix with tests | Each finding fixed or accepted via ADR |
| **performance** | Baseline → hypothesis → change → re-measure | Before/after against budget |
| **infra** | Plan + blast radius + rollback → least privilege → dry run | Reviewed plan output |
| **dependency** | Verify (AGENTS §17.3) → changelog → lockfile → tests → scan → ADR | No new high/critical issues |
| **data-migration** | Expand → migrate → contract; reversible; tested on realistic data → ADR | Up and down tested |
| **docs** | Verify every claim | Docs match reality |
| **investigation** | Evidence → options → recommendation (`ai-explore`). **No code** | Facts vs beliefs; ADR if a decision was made |
| **review** | CODE_REVIEW + SECURITY_REVIEW + spec conformance. **No edits** | Findings + verdict |
| **question** | Cited answer; no file changes | Accurate |

### SDD phases, outputs and gates
| # | Phase | Command | Output | Gate |
|---|-------|---------|--------|------|
| 0 | Explore (optional) | `ai-explore` | Options + recommendation, no files changed | — |
| 1 | Propose (+ discovery) | `ai-propose` | proposal.md, deltas, requirements checklist | ⛔ R2 (R1: one combined gate when fast-forwarding) |
| 2 | Clarify (repeatable) | `ai-clarify` | Clarifications recorded; no critical `[NEEDS CLARIFICATION]` | Required before the R2 design |
| 3 | Design | `ai-design` | design.md with constitution check + threat model | ⛔ R2 |
| 4 | Tasks | `ai-breakdown` | tasks.md | ⛔ R2 |
| 5 | Analyze | `ai-analyze` | Read-only consistency report | No CRITICAL findings |
| 6 | Build | `ai-build` | Code + tests, task by task, checkpointed | — |
| 7 | Verify / converge | `ai-verify` | Code ↔ spec convergence; gaps become new tasks | All scenarios pass |
| 8 | Archive | `ai-archive` | Deltas merged into `openspec/specs/`; folder moved to `archive/` | Human confirms merge/deploy |

### Example requirement
```
### Requirement: Cancel within time window [ORD-3]
WHEN a customer cancels their own order within 5 minutes of placing it, THE SYSTEM SHALL mark it cancelled.

#### Scenario: Cancel inside window
- **GIVEN** an order placed 2 minutes ago by the customer
- **WHEN** the customer requests cancellation
- **THEN** the order status is "cancelled" and the customer is notified

#### Scenario: Another user's order (abuse)
- **WHEN** a different user requests cancellation of that order
- **THEN** the system responds 404 and reveals nothing about the order
```

## 2. Report template (every R1+ task)
```
## Summary            <1–3 sentences>
## Change             openspec/changes/<id> (phase) · tasks x/y
## Scenarios
- [x] ORD-3 "Cancel inside window" — L3: <test/command/output>
- [ ] ORD-4 … — NOT verified — <why, how>
## Changes            path — what & why
## Decisions          ADR-NNN … (proposed|accepted) · none
## Lessons            L-NNN … (new|hit) · none
## Security & lenses  …
## Verification       <commands + key output>
## Risks / assumptions / parking lot
## Next step          <single next action>   (resume packet updated ✓)
```

**Silent pre-report self-check:**
- [ ] In scope?
- [ ] Spec and code agree?
- [ ] ADRs and lessons recorded?
- [ ] Resume packet updated?
- [ ] Evidence for every claim?
- [ ] No secrets, PII, TODOs or debug code?
- [ ] Authn, authz and validation in place?
- [ ] No weakened tests?
- [ ] Verification level at or above the minimum?

## 3. Handoff log entry
```
### <YYYY-MM-DD> — <change-id> (<type>, <tier>) — tool/model: <…>
Status: done | in progress | blocked   Verification: L_
Done: …   Next: <single step>   Decisions: ADR-…   Lessons: L-…   Open questions: …
```

## 4. Decision-log triggers (full list)
Record an ADR whenever:
- you choose between viable approaches (architecture, pattern, library, data model, API, algorithm)
- you add, remove or upgrade a dependency, tool or service
- you set or change a convention
- you make a schema or contract choice
- there's a security trade-off, or a risk is accepted
- you deviate from a spec, convention or ADR
- a clarification is resolved as a real decision, or the human decides something in chat

`Source` = the change ID and section, or the session. Sequential IDs, with an index row for each.

## 5. Learning-loop metrics (for `ai-retro`)
Per archived change:
- rework count
- questions asked after approval
- review defects
- drift events
- verification level reached
- lesson hits

Promote a project lesson with `hits ≥ 2` or high impact → `PROJECT_BRIEF → Project rules for AI`. A team-wide lesson → `docs/ai/PLAYBOOK_PROPOSALS.md` as a concrete proposed edit to the kit, which a human submits by PR.

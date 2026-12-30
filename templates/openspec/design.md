# Design: <change-id>

- **Status:** draft | approved   **Implements:** proposal.md + deltas ([CAP-n] …)   **Updated:** YYYY-MM-DD

## 1. Technical context
- Stack / modules affected (paths): …
- Constraints, performance targets: …

## 2. Constitution check (pre-design)
| Gate | Pass / Fail | Notes |
|------|-------------|-------|
| Simplicity (minimum components, no speculative future-proofing) | | |
| Anti-abstraction (use the framework directly; no needless wrappers) | | |
| Integration-first (contracts defined; contract tests planned) | | |
| Security-by-default (threat model → requirements) | | |
| Test-first (a test per scenario) | | |
| Project rules, accepted ADRs, active learnings | | |

## 3. Research & decisions
| Unknown | Finding | Decision | ADR |
|---------|---------|----------|-----|

## 4. Data model
<Entities, fields, constraints, indexes. Migration: expand → migrate → contract. Rollback.>

## 5. Contracts
### `POST /api/<resource>/:id/<action>`
- **Auth:** <roles>; object-level rule: <…>
- **Request:** `{…}`, validation: …
- **Responses:** 200 · 400 · 401 · 404 (not found or not owned) · 409 · 429
- **Compatibility:** … · **Contract test:** …

## 6. Key flows
```mermaid
sequenceDiagram
  participant U as User
  participant API
  participant DB
  U->>API: request
  API->>DB: owner-scoped query
  DB-->>API: row
  API-->>U: response
```
Failure path: …

## 7. Error handling & resilience
<Timeouts, retries (idempotent only), idempotency keys, transactions, degradation.>

## 8. Threat model (required for R2+)
- **Trust boundaries:** … · **Assets & classification:** …

| # | STRIDE | Threat | L | I | Mitigation | Requirement |
|---|--------|--------|---|---|------------|-------------|
| 1 | E/I | IDOR on :id | H | H | owner-scoped query | [ORD-5] |

- **Abuse cases** (at least 3): As an attacker, I …

## 9. Observability
<Logs (no PII), metrics, audit events, alerts.>

## 10. Test strategy
| Requirement / scenario | Layer | Test name |
|------------------------|-------|-----------|

## 11. Quickstart: validation scenarios
1. <Manual end-to-end steps that prove the feature works, including an error case>

## 12. Rollout & rollback
<Feature flag, deploy and migration order, how to undo.>

## 13. Alternatives considered
| Option | Pros | Cons | Why not |
|--------|------|------|---------|

## 14. Complexity tracking (only for failed gates)
| Gate violated | Why it's needed | Simpler alternative rejected because |
|---------------|-----------------|--------------------------------------|

## 15. Constitution check (post-design)
<Re-run the §2 gates: all pass, or justified in §14.>

## Approval
- [ ] Approved by <name> on YYYY-MM-DD (ADRs in §3 move to accepted)

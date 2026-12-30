# Decision Log (ADRs)

> The project's long-term memory of **why** things are the way they are.
> **The AI maintains this file**: it reads it before deciding and records new decisions as they happen (AGENTS.md §5).
> Rules: number sequentially · never rewrite old entries (add a superseding ADR, and change only the old entry's status line) · `proposed` = AI-made, awaiting human review · `accepted` = human approved.

## Index
| ADR | Title | Status | Date | Spec |
|-----|-------|--------|------|------|
| ADR-000 | Baseline stack & conventions | accepted | YYYY-MM-DD | n/a |

---

## ADR-000: Baseline stack & conventions
- **Date:** YYYY-MM-DD
- **Status:** accepted
- **Decided by:** <human> (baseline recorded at bootstrap)
- **Source:** bootstrap
- **Context:** The existing technology and conventions of this repository, recorded so the AI treats them as settled.
- **Decision:** <e.g. React + Vite frontend; Node/Express API; PostgreSQL; JWT in HttpOnly cookie; Jest + Supertest; ESLint + Prettier>
- **Alternatives considered:** n/a (existing)
- **Consequences:** New work follows these unless a superseding ADR is accepted.

---

<!-- Copy this block for each new decision -->
## ADR-NNN: <short decision title>
- **Date:** YYYY-MM-DD
- **Status:** proposed | accepted | superseded by ADR-NNN
- **Decided by:** <human name> | AI — pending review
- **Source:** openspec/changes/<change-id> (design §x) | bugfix <ticket> | session YYYY-MM-DD
- **Context:** <the problem, the constraints and forces at play>
- **Decision:** <what we chose, stated precisely>
- **Alternatives considered:** <option: why rejected> · <option: why rejected>
- **Consequences:** <trade-offs accepted, follow-ups, what this makes easier or harder>
- **Risk accepted by:** <name> (only if a security or other risk was knowingly accepted)

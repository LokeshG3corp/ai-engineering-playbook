# openspec/

Spec-Driven Delivery for this repo (OpenSpec format, team playbook process). Works with or without the OpenSpec CLI.

- `specs/<capability>/spec.md`: **current truth**, how the system behaves now. Changed only by archiving a change.
- `changes/<change-id>/`: proposed and in-flight changes: `proposal.md`, delta `specs/`, `design.md`, `tasks.md`, `checklists/`.
- `changes/archive/YYYY-MM-DD-<change-id>/`: completed changes.

Flow: explore → **propose** (with the discovery interview) → clarify → design → tasks → analyze → build → verify → archive.
Project context and constitution: `docs/ai/PROJECT_BRIEF.md`, `docs/ai/DECISIONS.md`, `docs/ai/LEARNINGS.md`, and the team AGENTS.md.

## Active changes
| Change | Tier | Phase | Owner | Updated |
|--------|------|-------|-------|---------|

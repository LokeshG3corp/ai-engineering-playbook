## Summary
<!-- 1–3 sentences: what changed and why. -->

**Change:** `openspec/changes/<change-id>` (phase) · tasks: x/y · or N/A (R0)
**Type:** feature | bugfix | refactor | test | security | performance | infra | dependency | data-migration | docs
**Risk tier:** R0 | R1 | R2 | R3, because <trigger>        **AI-assisted:** yes | no
**Decisions (ADRs):** ADR-NNN <title> (proposed/accepted) · none

## Requirements & verification
<!-- L1 lint/types · L2 unit · L3 integration/E2E · L4 manual in running app · L5 staging -->
| Requirement / scenario | Test | Level | Result |
|------------------------|------|-------|--------|
| [ORD-1] Cancel within window | "[ORD-1] cancels within 5 min" | L3 | ✅ |

## Security (required for R2+)
- [ ] Threat model in design §8 (or N/A)
- [ ] SECURITY_REVIEW checklist completed
- [ ] Authn + object-level authz + input validation on all new/changed entry points
- [ ] No secrets/PII in code, logs, tests; no security controls disabled
- [ ] New dependencies verified, approved, ADR recorded (or none)
- [ ] Security tests (other user/tenant/role, validation, abuse)

## Production readiness
- [ ] Error/loading/empty states · [ ] Timeouts/retries · [ ] Logs/metrics · [ ] Backward compatible
- [ ] Migration reversible / N/A · [ ] Feature flag / N/A · [ ] Docs & `.env.example` updated

## Rollback plan
<!-- How to undo safely. -->

## Reviewer checklist
- [ ] Code matches the approved change; every change traces to a task/requirement; specs will be archived after merge
- [ ] Decisions in the code are recorded as ADRs; proposed ADRs reviewed
- [ ] I read every line and can explain it
- [ ] No hallucinated APIs, packages or config
- [ ] Tests assert real behaviour and none were weakened
- [ ] Second reviewer for auth / payments / migrations / infra

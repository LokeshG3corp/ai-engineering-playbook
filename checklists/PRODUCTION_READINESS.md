# Production Readiness Checklist

> Go through the sections that apply to the change. Mark N/A only after you have actually considered the section.
> ⛔ = release blocker if it fails.

## 1. Correctness
- [ ] ⛔ Every acceptance criterion is met and verified
- [ ] Edge cases: empty, null/undefined, zero, negative, max length/size, duplicates
- [ ] Unicode, emoji, RTL text, special characters
- [ ] Time zones, DST, locale-specific number/date formats
- [ ] Concurrency: two users or tabs doing the same thing at once, race conditions
- [ ] Rounding and money handled with integer minor units or decimal types, never floats

## 2. Security
> The quick check is below. For R2+ changes, complete `SECURITY_REVIEW.md` in full.
- [ ] ⛔ Server-side validation of all input (type, length, format, range)
- [ ] ⛔ Authentication required where it should be
- [ ] ⛔ Authorization checked on **every** endpoint/action, including object-level checks (user A cannot read user B's resource by changing an ID)
- [ ] ⛔ No injection: parameterised queries, no string-built SQL/shell, output encoded against XSS
- [ ] ⛔ No secrets in code, logs, error messages, client bundles or commits
- [ ] CSRF protection for cookie-based auth; secure, HttpOnly, SameSite cookies
- [ ] Rate limiting / brute-force protection on auth and expensive endpoints
- [ ] File uploads: type/size checks, stored outside web root, scanned if required
- [ ] Security headers (CSP, HSTS, X-Content-Type-Options)
- [ ] New dependencies checked for known vulnerabilities and acceptable licences
- [ ] Errors shown to users never expose stack traces or internals

## 3. Data integrity
- [ ] ⛔ Multi-step writes wrapped in transactions
- [ ] ⛔ Migrations are reversible (or have a documented rollback) and safe on existing data
- [ ] Writes are idempotent where retries are possible (payments, webhooks, queue consumers)
- [ ] Constraints enforced in the DB (unique, foreign key, not null), not only in code
- [ ] Soft vs hard delete decided deliberately; cascades understood
- [ ] Backfill plan for new required fields

## 4. Reliability & resilience
- [ ] ⛔ Timeouts on every outbound call (HTTP, DB, queue)
- [ ] Retries with exponential backoff + jitter, only on idempotent operations
- [ ] Graceful degradation when a dependency is down
- [ ] No unhandled promise rejections or exceptions; global error handler in place
- [ ] Resource cleanup (connections, file handles, listeners, intervals)
- [ ] Behaviour under partial failure is defined

## 5. Performance & scalability
- [ ] No N+1 queries; indexes exist for new query patterns
- [ ] Lists are paginated / bounded
- [ ] Payload sizes reasonable; images/assets optimised
- [ ] Expensive work moved off the request path (queue/background) where appropriate
- [ ] Caching considered, with a correct invalidation strategy
- [ ] Meets the performance budget in PROJECT_BRIEF

## 6. Observability
- [ ] Structured logs with request/correlation ID at the right level
- [ ] ⛔ No PII, tokens or secrets in logs
- [ ] Errors reported to monitoring with enough context to debug
- [ ] Metrics/alerts for new critical paths (error rate, latency, queue depth)
- [ ] Health check covers any new dependency

## 7. UX states & frontend
- [ ] Loading, empty, error, partial and success states all designed and implemented
- [ ] Double-submit / double-click protection
- [ ] Optimistic updates roll back on failure
- [ ] Forms: inline validation, preserved input on error, clear messages
- [ ] Responsive on mobile / tablet / desktop
- [ ] Works on slow networks; no layout shift

## 8. Accessibility (WCAG 2.2 AA)
- [ ] Semantic HTML; buttons are `<button>`, links are `<a>`
- [ ] All inputs have labels; images have alt text
- [ ] Fully keyboard operable; visible focus; logical focus order
- [ ] Colour contrast ≥ 4.5:1 for text; information not conveyed by colour alone
- [ ] Screen reader announcements for dynamic content (aria-live)

## 9. Compatibility & contracts
- [ ] ⛔ Public API changes are backward-compatible or versioned
- [ ] Old clients (mobile apps, cached SPA bundles) keep working during the rollout
- [ ] New env vars/config documented and present in every environment
- [ ] Supported browsers/devices tested

## 10. Tests
- [ ] ⛔ Tests fail if the feature is broken (checked by breaking it once, or by reasoning it through)
- [ ] Unit tests for business logic; integration tests for DB/API boundaries
- [ ] Regression test for every bug fix
- [ ] No flaky tests introduced; no `.only` / `.skip` left behind
- [ ] Test data contains no real PII

## 11. Privacy & compliance
- [ ] Collect only the data that is needed; retention defined
- [ ] PII encrypted at rest/in transit as required
- [ ] Consent / legal basis for new data use
- [ ] Audit log for sensitive actions (refunds, role changes, data export)
- [ ] User data export/deletion still works

## 12. Operability (deploy & run)
- [ ] ⛔ Rollback plan exists and is realistic
- [ ] Risky changes behind a feature flag
- [ ] Migration and deploy order correct (expand → migrate → contract)
- [ ] Runbook / README updated for new operational steps
- [ ] Works with zero-downtime deploys (multiple versions running at once)

## 13. Maintainability
- [ ] Follows existing patterns and conventions
- [ ] No dead code, commented-out code or debug logs
- [ ] No duplicated logic; shared code reused
- [ ] Names are clear; comments explain *why*
- [ ] Docs updated (README, API docs, ADR if a decision was made)

## 14. Cost
- [ ] New infra, third-party API calls or storage growth estimated
- [ ] No unbounded loops calling paid APIs
- [ ] Cheaper equivalent considered

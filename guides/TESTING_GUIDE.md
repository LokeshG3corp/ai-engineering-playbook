# Testing Guide (AI reference)

> Load this for every `test` task, and whenever you write tests for a feature or bugfix.
> Purpose of a test: **fail when the product is broken, pass when it works, and tell you why.** A test that can't fail has no value.

---

## 1. Test strategy: what goes where

| Layer | Tests what | Speed | Share of tests | Mock |
|-------|-----------|-------|----------------|------|
| **Static** | Types, lint, security lint | instant | n/a | n/a |
| **Unit** | Pure logic: calculations, validation, state machines, mappers | ms | many | Only true boundaries (clock, randomness, network) |
| **Integration** | Module plus real collaborators: DB queries, HTTP handlers, queues, repositories | 10–500 ms | solid core | External third parties only (use fakes/contract stubs) |
| **Contract** | API shape between services/clients (consumer-driven) | fast | per integration | The other side |
| **E2E** | Critical user journeys through the real UI/API | seconds | few (top journeys only) | Nothing (or only paid third parties) |
| **Non-functional** | Performance, security, accessibility, resilience | varies | targeted | n/a |

**Rules of thumb**
- Put each behaviour at the **lowest layer that can prove it**. Business rules go in unit tests; "the query really filters by tenant" goes in an integration test; "a customer can check out" goes in E2E.
- Mock **at the boundaries**, not your own modules. Over-mocking produces tests that pass while the product is broken.
- Use the project's existing test framework, folder layout, helpers and naming. Don't introduce a new framework.

---

## 2. Test design techniques (use them deliberately and name them in test plans)

| Technique | Use for | Example |
|-----------|---------|---------|
| **Equivalence partitioning** | Inputs with classes that behave alike | qty: invalid (<1), valid (1–99), invalid (>99) |
| **Boundary value analysis** | Limits | 0, 1, 99, 100; empty string, max length, max+1 |
| **Decision tables** | Combinations of conditions | member × coupon × weekend → discount |
| **State transition** | Workflows/lifecycles | order: placed → paid → shipped; illegal: placed → shipped |
| **Pairwise** | Many parameters | browser × OS × locale |
| **Error guessing / negative testing** | Known failure modes | null, unicode, emoji, SQL/HTML payloads, huge payloads, duplicate submit |
| **Abuse cases** | Security | other user's ID, role escalation, replay, parallel double-spend |
| **Property-based** | Invariants | `decode(encode(x)) == x`; total ≥ 0 for all carts |

**For every acceptance criterion, cover at least:** the happy path, one boundary, one invalid input and one authorization/abuse case (where relevant).

---

## 3. Writing good tests

- **Structure:** Arrange → Act → Assert. One behaviour per test.
- **Naming:** describe behaviour and expectation: `rejects cancellation after 5 minutes`, `returns 404 when order belongs to another user`.
- **Assert outcomes, not implementation.** Check return values, persisted state, HTTP status and body, rendered output and emitted events, not private calls.
- **Use specific assertions.** `expect(total).toBe(1050)`, not `toBeTruthy()`. Check error type and message, not just that "it throws".
- **Deterministic:**
  - control time (fake clocks), randomness (seeds) and network
  - no `sleep`; wait on conditions instead
  - no dependence on test order or wall-clock time zone
- **Isolated:**
  - each test sets up its own data and cleans up (transactions/rollback or a fresh fixture)
  - no shared mutable state
- **Fast:** keep unit tests in the milliseconds; parallelise suites where supported.
- **Readable:** a failing test should explain the problem without a debugger. Use builders/factories for test data, not giant fixtures.
- **Test data:** synthetic only. Never real PII or production dumps.
- **Never commit** `.only`, `.skip`, `xit`, `fdescribe` or commented-out tests.

---

## 4. Proving a test is meaningful

A test is only useful if it fails when the product is broken. Use at least one of these:
1. **Red first.** Write the test, watch it fail for the *right reason*, then implement.
2. **Mutation check.** Temporarily break the code (flip a condition, remove a check) and confirm the test fails. Revert the break afterwards.
3. **Mutation testing tools** where the project has them (Stryker, mutmut, PIT).

**Coverage:** a coverage percentage is a *signal*, not a goal. 100% coverage with weak assertions is worthless. Prioritise coverage of:
- money, auth/authz, data writes and state machines
- recently buggy code
- complex branching

---

## 5. Bug fixes and regression tests

1. Reproduce the bug with a **failing test** at the lowest layer that captures it.
2. Fix the code. The test passes.
3. Keep the test, named after the behaviour (not the ticket number alone).
4. Look for the same pattern elsewhere and report it (Parking lot unless it's in scope).

---

## 6. Flaky tests

- **Never** "fix" a flaky test by adding retries, longer sleeps or skips without a root cause.
- Common causes: shared state, order dependence, real time and time zones, unawaited promises, race conditions, network calls, animation timing, unstable selectors.
- Fixes: isolate data, use fake clocks, wait on explicit conditions, use stable selectors (`getByRole`, `data-testid`), stub the network.
- If you can't fix it now, quarantine it with a ticket and an owner, and report it. Don't silently skip it.

---

## 7. Frontend and E2E

- Query the way users do: by role, label and text (Testing Library / Playwright locators). Avoid brittle CSS/XPath.
- Cover **loading, empty, error and success** states, form validation messages and disabled/double-submit behaviour.
- E2E only for critical journeys (sign up, log in, core purchase/order flow, admin critical action). Keep them independent and seeded.
- Visual/snapshot tests: small and intentional. Review snapshot diffs; never blindly update them.
- Accessibility: automated checks (axe, Lighthouse) plus keyboard-only navigation of new UI.

---

## 8. API and integration tests

For each endpoint, test:
- success with a valid payload (status, body shape, persisted state)
- validation: missing, invalid and oversized fields → 400 with a useful message
- authn: missing or invalid token → 401
- authz: other user's/tenant's object → 403/404; insufficient role → 403
- not found → 404; conflict/duplicate → 409; idempotent retry → same result
- pagination limits; filtering and sorting
- dependency failure → graceful error (5xx with a generic message, no leaked internals)
- use a real test DB (container or in-memory equivalent of the **same engine** where possible)

---

## 9. Non-functional testing

| Type | When | How |
|------|------|-----|
| **Performance/load** | New hot paths, budgets in PROJECT_BRIEF | Baseline → change → compare p50/p95/p99 and error rate (k6, JMeter, Locust, autocannon). Local or staging only |
| **Security** | R2+ changes | SECURITY_GUIDE §15 tests + scanners |
| **Accessibility** | New/changed UI | axe + keyboard + screen-reader spot check |
| **Resilience** | External dependencies | Simulate timeouts, 5xx and slow responses; verify retries, backoff and degradation |
| **Compatibility** | Public APIs/clients | Contract tests; old client against new server |
| **Migration** | Schema changes | Up and down on a realistic data copy; time it |

---

## 10. Test plan format (for `test` tasks and R2+ features)

```
## Test plan: <feature>
Scope: <what is / isn't covered>
Risks prioritised: <top risks, highest first>

| ID | AC / risk | Layer | Technique | Case | Expected |
|----|-----------|-------|-----------|------|----------|
| T1 | AC1 | integration | happy path | owner cancels within 5 min | 200, status=cancelled |
| T2 | AC1 | unit | boundary | at exactly 5:00 | rejected |
| T3 | AC2 | integration | abuse | other user cancels | 404 |

Test data: <factories/seeds>
Environments: <local/CI>
Exit criteria: <all pass, no flakes over 3 runs, coverage of listed risks>
```

---

## 11. Bug report format

```
Title: <component>: <observed behaviour> when <condition>
Severity: critical | high | medium | low     Environment: <local/staging, version/commit>
Steps to reproduce: 1. … 2. … 3. …
Expected: …
Actual: … (exact error/output, screenshot)
Frequency: always | intermittent (x/10)
Notes / suspected cause: … (file:line if known)
```

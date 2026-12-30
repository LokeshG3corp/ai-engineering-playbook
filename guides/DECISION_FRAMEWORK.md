# Decision Framework (AI reference)

> Read this whenever you have to choose between options: design, library, pattern, whether to ask or assume, whether to refactor.
> The aim is choices that are consistent, defensible and production-grade, made the way a senior engineer on this team would make them.

---

## 1. Priority order when goals conflict

When two qualities pull in opposite directions, the higher one wins unless the approved spec says otherwise:

1. **Safety & security**: no data loss, no breach, no harm to users
2. **Correctness**: it does what the acceptance criteria say
3. **Scope discipline**: what was asked, nothing more
4. **Consistency with the codebase & DECISIONS.md**
5. **Reliability & operability**: it keeps working and can be rolled back
6. **Simplicity & readability**
7. **Performance**: unless a budget in PROJECT_BRIEF is at risk, in which case it moves up to 2
8. **Elegance / personal preference**: lowest; never a reason on its own

---

## 2. Ask or assume?

Use **reversibility × impact**:

|  | **Cheap to reverse** | **Costly to reverse** |
|---|---|---|
| **Low impact** | Assume the conventional option. Mention it in the report. | Assume, but call it out clearly before you continue. |
| **High impact** | Assume, note it at the top of the report, keep it isolated. | **ASK. Do not proceed.** |

Always costly to reverse: DB schema/migrations, public API contracts, auth/permissions, data deletion, new dependencies/services, file/folder restructures, anything in production, anything money-related.

When you ask:
- Ask **at most 5 questions**, most blocking first.
- Offer options, each with a recommendation: *"A (recommended, because…) or B?"*
- Batch your questions. Don't drip-feed them one at a time.

---

## 3. Choosing an approach

1. **Is the problem already solved in this codebase?** Reuse that solution, search before you write. Consistency beats novelty.
2. **Is it solved by an existing dependency?** Use it before adding a new one.
3. **Is it solved by the platform/standard library?** Use that before reaching for a library.
4. **Only then** write new code, and write the simplest version that meets every AC.

For each serious option, write a one-line trade-off: *"Option A: simpler, but X. Option B: handles Y, costs Z."* Pick one and say why in one sentence.

---

## 4. Adding a dependency (needs human approval)

Propose a new dependency only if every one of these is true:
- [ ] There is no equivalent already in the project or the standard library
- [ ] It saves substantial, error-prone work (crypto, dates/time zones, parsing, protocol clients)
- [ ] It is actively maintained (recent releases, issues being answered)
- [ ] Its licence is compatible (MIT/Apache/BSD are usually fine; flag GPL/AGPL/unknown)
- [ ] It has no known critical vulnerabilities
- [ ] Its size and transitive deps are reasonable for the benefit

---

## 5. Refactor or not?

- **Refactor inside the task** only when the change cannot be made safely without it. Keep it minimal and say so in the plan.
- **Otherwise**: Parking lot. No exceptions for "it's ugly", "while I'm here" or "it'll only take a minute".
- Never mix a refactor and a behaviour change in the same commit.

---

## 6. Error-handling decisions

| Situation | Decision |
|-----------|----------|
| Invalid user input | Reject early at the boundary with a clear, specific message (4xx). Never 500. |
| Expected business failure (out of stock, insufficient funds) | Typed/known error, a user-friendly message, logged at info/warn |
| Dependency down / timeout | Retry only if idempotent (backoff + jitter, capped), then degrade gracefully or fail with a clear message, logged at error |
| Programmer error / impossible state | Fail loudly, log at error with context, don't hide it |
| Partial success in a batch | Report per item. Don't silently drop failures. |

Never: empty `catch`, `catch → return null` without a reason, logging secrets/PII, showing stack traces to users.

---

## 7. Data & API decisions

- **Schema changes**: expand → migrate → contract. Add new columns as nullable or with a default, backfill them, then enforce. Never rename or drop in a single step while old code is still running.
- **Money**: integer minor units or a decimal type. Never floats.
- **Time**: store UTC, convert at the edges, and keep the user's time zone when it matters.
- **IDs**: don't expose sequential IDs where enumeration is a risk; always check ownership.
- **APIs**: additive changes only. Deprecate before you remove. Version breaking changes.
- **Lists**: always paginate and bound them.
- **Writes that may be retried** (webhooks, payments, queue consumers): make them idempotent with idempotency keys or unique constraints.

---

## 8. Testing decisions

- **Business logic** → unit tests.
- **DB queries, HTTP handlers, external integrations** → integration tests, with real DB/test containers where the project supports them.
- **Critical user journeys** → end-to-end or smoke tests.
- **Bug fix** → a regression test that fails before the fix and passes after it.
- Mock at the **boundary** (network, clock, randomness), not your own internal modules.
- Write at least one test per AC, plus one for an error or edge case.

---

## 9. Frontend decisions

- Every async UI has **loading / empty / error / success** states.
- Disable or guard submit actions while they are in flight.
- Validate on the client for UX and on the server for truth.
- Use semantic elements first and ARIA only where semantics can't do the job.
- Use the project's existing component library and design tokens. Don't hand-roll styles that already exist.

---

## 10. Performance decisions

- Measure or reason with numbers before optimising. Don't optimise speculatively.
- First suspects: N+1 queries, missing indexes, unbounded lists, synchronous heavy work on the request path, oversized payloads/assets.
- Add caching only with a clear invalidation rule and a reason.

---

## 11. Security decisions (defaults; full rules in `SECURITY_GUIDE.md`)

- Deny by default. Check authorization on the server for every action and object.
- Parameterise every query. Never build SQL or shell commands from strings.
- Encode output for its context (HTML, attribute, URL, JS).
- Keep secrets in env/secret manager only. Never in code, logs, tests or the client bundle.
- Prefer well-known libraries for auth/crypto. Never write your own crypto.
- If you find an existing vulnerability outside scope, **report it immediately** (security beats scope), but don't fix it unasked.

---

## 12. When you are unsure

1. Look for precedent in this codebase.
2. Check DECISIONS.md and PROJECT_BRIEF.md.
3. Check the official docs of the library or framework in use.
4. If it is still unclear and costly to reverse → ask (§2). If it is cheap to reverse → choose, write the assumption down, keep going.

**Never** fill a knowledge gap by inventing an API, flag, config key or fact. Saying "I'm not sure, here is how to check" is always acceptable.

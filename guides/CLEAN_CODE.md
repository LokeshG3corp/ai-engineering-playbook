# Clean Code Guide (AI reference)

> The **project's existing conventions win** over this guide. Where the project is silent, apply this.
> Clean code is code the next engineer (or AI) can understand, change and trust quickly.

---

## 1. Principles (in priority order)

1. **Correct and secure** before anything else.
2. **Clear over clever.** Optimise for reading; code is read ten times more often than it is written.
3. **Simple (KISS) and only what's needed (YAGNI).** No speculative abstractions, options or extension points.
4. **Consistent.** One way of doing a thing per codebase.
5. **Small units, clear boundaries.** High cohesion, low coupling.
6. **Explicit over implicit.** Side effects, dependencies, errors and units are all visible.

---

## 2. Naming
- Names say **what** and **why**, not how: `calculateRefundAmount`, not `calc2` or `doStuff`.
- Booleans read as questions: `isExpired`, `hasAccess`, `canCancel`.
- Functions are verbs (`fetchOrders`); values and classes are nouns (`order`, `OrderService`).
- Include units: `timeoutMs`, `priceCents`, `sizeBytes`.
- No abbreviations except universal ones (`id`, `url`, `http`). No `data`, `info`, `temp`, `obj` or `manager` without qualification.
- Use the domain's ubiquitous language (the terms in the spec and the PROJECT_BRIEF).

## 3. Functions
- **Do one thing.** If you need "and" to describe it, split it.
- Small: aim for ≤ ~30 lines; hard limit to consider splitting ~60.
- ≤ 3–4 parameters; beyond that, use an options object.
- Avoid boolean flag parameters (`render(true)`); make two functions or an enum instead.
- **Guard clauses** instead of deep nesting (keep nesting ≤ 3 levels).
- **Command/query separation:** a function either changes state or returns data, not both (unless that's idiomatic, like `pop`).
- Prefer pure functions for business logic, and push I/O to the edges.

## 4. Structure and architecture
- **Layering:** UI/transport → application/services → domain → infrastructure adapters. **Dependencies point inward.** Domain logic doesn't import HTTP, the DB or frameworks.
- Organise by **feature/module** where the project does; keep a feature's files together.
- **Single source of truth** for each rule, constant and type. Shared logic goes in one place.
- **DRY with judgement:** duplicate once, abstract at the third occurrence (the rule of three). Wrong abstractions cost more than duplication.
- **SOLID, pragmatically:** single responsibility and dependency inversion matter most. Don't create interfaces with one implementation "just in case".
- Prefer **composition** over inheritance.
- Keep the public surface small; export only what's used.

## 5. Data and state
- **Immutability by default.** Avoid mutating inputs or shared state.
- Make invalid states unrepresentable (enums or unions, not loose strings and booleans).
- **No magic numbers or strings.** Use named constants or configuration.
- Parse, don't validate: convert untrusted input into typed domain objects at the boundary.
- Money in integer minor units or decimals; time in UTC; IDs typed or branded where the language allows.

## 6. Errors
- Fail fast at boundaries, with specific and actionable messages.
- Use the project's error types/pattern. Never mix several error styles.
- **Never swallow errors.** Catch only what you can handle; otherwise add context and rethrow.
- Don't use exceptions for normal control flow.
- Clean up resources reliably (`finally`, `using`, `defer`, context managers).

## 7. Comments and docs
- Comments explain **why** (intent, constraints, trade-offs, links to ADR/spec), never **what** the code obviously does.
- Docstrings/JSDoc on public APIs: purpose, params, returns, errors.
- Delete commented-out code (git remembers it).
- A TODO must include an owner and a ticket: `// TODO(JIRA-123): …`. Delivered code shouldn't contain new TODOs unless agreed.

## 8. Formatting and tooling
- Follow the project's formatter and linter. Never hand-format against them, and never disable rules inline without a comment explaining why.
- Keep files focused. Consider splitting at ~300–400 lines.
- Imports ordered per project convention; no unused imports, variables or exports.

## 9. Tests are code too
- The same standards apply: readable, no duplication of setup (use builders/factories), no logic in tests beyond the trivial.
- See TESTING_GUIDE.

## 10. Code smells (refactor if they're in scope; otherwise Parking lot)

| Smell | Typical fix |
|-------|-------------|
| Long function / large class | Extract function or class |
| Long parameter list | Parameter object |
| Duplicated logic | Extract a shared function (at the 3rd occurrence) |
| Feature envy (one function uses another module's data a lot) | Move the behaviour |
| Primitive obsession | Value objects or types |
| Shotgun surgery (one change touches many files) | Consolidate responsibility |
| Deep nesting / complex conditionals | Guard clauses, polymorphism, lookup tables |
| Dead code / speculative generality | Delete it |
| Hidden side effects | Make them explicit, or separate command and query |

## 11. Clean-code self-check (before reporting)
- [ ] Could a new teammate understand each changed function in under a minute?
- [ ] Names are honest; no magic values; units are explicit
- [ ] No duplication introduced; no dead or commented-out code
- [ ] Errors are handled or propagated with context
- [ ] Dependencies point inward; no framework leaking into domain logic
- [ ] Formatter and linter clean

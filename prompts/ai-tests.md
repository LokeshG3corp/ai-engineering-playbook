---
description: Write or improve tests (from an approved plan or for a target), proving each test can fail
argument-hint: <target file/feature, or "the approved plan">
---
Write tests for: $ARGUMENTS

Load `{{PB}}/guides/TESTING_GUIDE.md`. Use the existing framework and conventions. No new test dependency without approval and an ADR.

Rules:
- Follow the approved test plan, or write a short one first.
- One behaviour per test, **named with its requirement ID and scenario**, Arrange-Act-Assert, with specific assertions.
- Deterministic and isolated: fake clocks and seeds, no sleeps, synthetic data. Mock only at the boundaries.
- **Don't change production code.** A test that exposes a real bug → STOP and report it (it becomes `ai-bugfix`).
- **Prove each test is meaningful:** a red run, or a temporary break that you then revert.
- Run the suite 2–3 times to catch flakiness. Checkpoint the resume packet.

Report: tests added (by ID and scenario), the proof that they fail when the code is broken, the pass/fail counts, and the scenarios still without tests. Update the change's coverage table. Capture a lesson if something non-obvious came up.

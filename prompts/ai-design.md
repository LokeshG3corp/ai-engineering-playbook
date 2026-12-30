---
description: SDD phase 3. Technical design with constitution gates, research/ADRs, contracts and threat model. No code
argument-hint: [change-id]
---
Design the change: $ARGUMENTS
(If no change ID is given, use the change in the PROGRESS resume packet.)

Follow `{{PB}}/guides/SDD.md` §3.3. Do NOT write application code. The proposal must be approved, with no critical `[NEEDS CLARIFICATION]` left (otherwise run `ai-clarify` first).

1. Re-read the proposal, the deltas, `docs/ai/DECISIONS.md`, the active learnings, and every file the design will touch.
2. Create or complete `openspec/changes/<id>/design.md` from `{{PB}}/templates/openspec/design.md`:
   - **constitution check before and after the design** (Simplicity, Anti-abstraction, Integration-first, Security-by-default, Test-first, project rules/ADRs/learnings); a failed gate goes in **Complexity tracking**, or the design changes
   - research and decisions: each unknown → finding → decision → **ADR** (`proposed`, `Source: <id> design §3`)
   - data model + migration + rollback; contracts with auth, validation and every status code, plus **contract tests**
   - a **threat model** for R2+ (`{{PB}}/guides/SECURITY_GUIDE.md` §2); add any mitigation that has no requirement to the deltas as a new requirement with an abuse scenario
   - test strategy (scenario → layer → test name); **quickstart validation scenarios**; rollout/rollback; alternatives
3. Re-validate the deltas if they changed (CLI `openspec validate`, or manually).
4. Update the resume packet. ⛔ Stop and show the design summary, the gate results, the ADRs proposed and the top risks.
   - On approval: design `Status: approved`, and its ADRs → `accepted` (`Decided by: <me>`).
   - Next step: `ai-breakdown`.

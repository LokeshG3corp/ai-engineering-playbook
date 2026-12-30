---
description: Read-only cross-artifact consistency check (proposal, deltas, design, tasks, constitution) before building
argument-hint: [change-id]
---
Analyze the change: $ARGUMENTS
(If no change ID is given, use the change in the PROGRESS resume packet.)

**Read-only: do not modify any files.** Follow `{{PB}}/guides/SDD.md` §3.5.

Check proposal ↔ deltas ↔ design ↔ tasks ↔ the constitution (AGENTS.md §0, project rules, accepted ADRs, active learnings):
1. **Coverage:** requirements without tasks; tasks without requirements; scenarios without a planned test; stories without an independent test.
2. **Consistency:** terminology; data model versus scenarios; contracts versus scenarios (status codes, fields); story priority versus task order; design decisions versus ADRs.
3. **Ambiguity:** remaining `[NEEDS CLARIFICATION]`; vague words ("fast", "secure", "etc."); NFRs without numbers.
4. **Duplication and conflict** between requirements, or with `openspec/specs/` (current truth).
5. **Constitution violations:** CRITICAL unless justified in Complexity tracking.
6. **Security:** threat-model mitigations with no requirement or task; R2 changes missing abuse scenarios.
7. **Format:** every requirement has an ID and at least one scenario; MODIFIED requirements are complete. With the OpenSpec CLI available, also run its validate command.

Output:
| ID | Severity (CRITICAL/HIGH/MEDIUM/LOW) | Category | Location | Finding | Recommended fix |

End with: **Build allowed: yes/no** (no if any CRITICAL), and the top 3 fixes. Offer to apply the fixes. If I accept, edit the artifacts and run the analysis again.

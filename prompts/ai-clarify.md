---
description: Structured ambiguity reduction. Up to 5 targeted questions per round; answers written into the spec. Repeatable
argument-hint: [change-id] [optional focus area, e.g. "security" or "data"]
---
Clarify the change: $ARGUMENTS
(If no change ID is given, use the change in the PROGRESS resume packet.)

Follow `{{PB}}/guides/DISCOVERY.md` and `{{PB}}/guides/SDD.md` §3.2.

1. Read `proposal.md`, the deltas and the checklist. Re-read the related code where it answers questions.
2. Score the 14 discovery categories (Clear / Partial / Missing), and list every `[NEEDS CLARIFICATION]` marker. If a focus area was given, prioritise it.
3. Ask **at most 5 questions** (highest impact × uncertainty), each with 2–4 options and one **Recommended**, citing evidence.
4. After I answer:
   - append the Q&A to `proposal.md → ## Clarifications → ### Session <today>`
   - **update** the affected requirements and scenarios, and remove the resolved markers
   - record an ADR for each answer that is a real decision
   - update the requirement checklist and the resume packet
5. Re-score the categories. If critical gaps remain, offer another round; otherwise say *"No critical ambiguity left. Ready for `ai-design`"* (R2) or *"Ready to build"* (R1).

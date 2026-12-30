# Requirement quality checklist: <change-id>
<!-- File: openspec/changes/<change-id>/checklists/requirements.md
     Unit tests for the spec itself. [x] means this criterion of the SPEC is satisfied, not that the work is done. -->

- [ ] No implementation details (frameworks, tables, libraries) in proposal/deltas
- [ ] Every requirement has an ID [CAP-n], a SHALL/MUST statement and at least one scenario
- [ ] Each story has error, edge and (where relevant) abuse scenarios
- [ ] Requirements are testable and unambiguous (no vague adjectives; NFRs have numbers)
- [ ] Stories are prioritised (P1 = MVP) and each has an independent test
- [ ] Out of scope is explicit; BREAKING changes are marked
- [ ] No [NEEDS CLARIFICATION] markers remain in critical categories
- [ ] Terminology consistent with PROJECT_BRIEF and existing `openspec/specs/`
- [ ] MODIFIED requirements are complete (not partial diffs); REMOVED ones have a reason and a migration
- [ ] Security, privacy and accessibility needs stated (or N/A with a reason)
- [ ] Success metric defined in "Why"

Reviewed by (human): <name> on YYYY-MM-DD

---
description: SDD phase 1. Discovery interview, then a change proposal with spec deltas (OpenSpec format) and a requirement checklist
argument-hint: <what you want to build or change>
---
Propose a change for: $ARGUMENTS

Follow `{{PB}}/guides/SDD.md` §3.1 and `{{PB}}/guides/DISCOVERY.md`. Do NOT write application code.

1. **Session start** (AGENTS.md §1): project memory (bootstrap if missing), active learnings, tooling detection (OpenSpec CLI? see `{{PB}}/guides/OPENSPEC_CLI.md`).
2. Print the `Intake:` line.
3. **Discovery interview:**
   - investigate the code and `openspec/specs/` first
   - score the 14 categories
   - ask rounds of at most 5 questions, with options and a Recommended answer each
   - continue until the exit criteria hold (DISCOVERY.md §3)
4. **Plan playback** (DISCOVERY.md §5). Wait for approval of the plan's direction.
5. **Create** `openspec/changes/<change-id>/` (verb-led kebab ID; check that it's unique). If the OpenSpec CLI is available, you may scaffold with it or its propose skill (check `--help`), then enrich the files to playbook standard:
   - `proposal.md` from `{{PB}}/templates/openspec/proposal.md`: Why/metric, What Changes (mark BREAKING), Impact, **prioritised stories with independent tests**, Out of scope, **Clarifications** (all Q&A from step 3), Assumptions
   - `specs/<capability>/spec.md` deltas from `{{PB}}/templates/openspec/spec-delta.md`, with **IDs, SHALL statements, and scenarios for happy, error, edge and abuse paths**. Reuse existing capability names; anything unresolved is marked `[NEEDS CLARIFICATION: …]`
   - `checklists/requirements.md` from `{{PB}}/templates/openspec/requirements-checklist.md`, filled in
   - **R1 fast-forward:** also create `tasks.md` (and design notes in the proposal), for one approval
   - brownfield: if a touched capability has no spec and the change is significant, draft a baseline `openspec/specs/<capability>/spec.md` with requirements marked `(observed)`
6. **Validate:** run `openspec validate <change-id>` if the CLI exists (strict mode per `--help`); otherwise run the manual checks (SDD.md §3.1).
7. Record ADRs for decisions made in the interview. Update `openspec/README.md` (active changes) and the PROGRESS resume packet.
8. ⛔ Stop and show: the stories, the number of requirements and scenarios, out of scope, the remaining open items, and the checklist result.
   - Next for R2: `ai-clarify` (if anything is open) → `ai-design`.
   - Next for R1: on approval → `ai-build`.

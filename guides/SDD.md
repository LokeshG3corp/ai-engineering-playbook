# Spec-Driven Delivery (AI reference): OpenSpec format + Spec Kit rigour

> **What we take from each:**
> - **OpenSpec:** a living source of truth (`specs/`) separate from proposed changes (`changes/`); delta specs (ADDED/MODIFIED/REMOVED/RENAMED); requirements with WHEN/THEN scenarios; explore → propose → apply → verify → archive; fast-forward for small changes; works with any AI tool; plain Markdown, brownfield-friendly.
> - **Spec Kit:** a project **constitution** with design gates and complexity tracking; `[NEEDS CLARIFICATION]` markers; a structured **clarify** loop recorded in the spec; requirement-quality **checklists** ("unit tests for English"); **prioritised, independently testable user stories**; phased tasks with `[P]` parallel markers; a read-only **analyze** cross-check; **converge** (code vs spec), with gaps appended as tasks; spec = what/why, plan = how.
> - **This playbook adds:** risk tiers that scale the ceremony, the discovery interview, threat models, ADRs, the learning loop, continuity across models, and verification levels.

---

## 1. Layout and naming

```
openspec/
├── README.md                              how this repo uses specs (template)
├── specs/<capability>/spec.md             CURRENT TRUTH (one folder per capability: orders, auth, menu…)
└── changes/
    ├── <change-id>/
    │   ├── proposal.md
    │   ├── specs/<capability>/spec.md     delta for each affected capability
    │   ├── design.md                      required for R2+, optional for R1
    │   ├── tasks.md
    │   └── checklists/requirements.md
    └── archive/YYYY-MM-DD-<change-id>/
```
- **Change ID:** verb-led kebab-case, unique: `add-order-cancellation`, `update-menu-search-ranking`, `fix-login-email-case`, `remove-legacy-coupons`.
- **Capability:** a noun for an area of behaviour (`orders`, `payments`, `auth`). Reuse existing capability names; check `openspec/specs/` first.
- **Requirement ID:** `[CAP-n]`, e.g. `[ORD-3]`, at the end of the requirement header. Never reuse or renumber an ID.
- Templates: `templates/openspec/` (proposal, spec-delta, capability-spec, design, tasks, requirements-checklist, README).

---

## 2. Writing requirements

```
### Requirement: <short name> [CAP-n]
<EARS statement with SHALL/MUST>:
  Ubiquitous  THE SYSTEM SHALL …
  Event       WHEN <trigger>, THE SYSTEM SHALL …
  State       WHILE <state>, THE SYSTEM SHALL …
  Unwanted    IF <condition>, THEN THE SYSTEM SHALL …
  Optional    WHERE <feature is enabled>, THE SYSTEM SHALL …

#### Scenario: <name>
- **GIVEN** <context>        (optional)
- **WHEN** <action/trigger>
- **THEN** <observable outcome>
- **AND** <further outcome>   (optional)
```
- Every requirement has **at least one scenario**. Cover error, edge and **abuse** scenarios, not only the happy path.
- **What, not how:** no frameworks, tables or libraries in specs (those go in design.md).
- **Testable, atomic and unambiguous:** no "fast", "user-friendly" or "etc.". Use numbers.
- Unknowns are marked inline: `[NEEDS CLARIFICATION: Which roles can cancel?]`.

### Delta rules (in `changes/<id>/specs/<cap>/spec.md`)
| Section | Contents |
|---------|----------|
| `## ADDED Requirements` | New requirements, with full text and scenarios |
| `## MODIFIED Requirements` | The **complete updated requirement**: same header/ID, full new text and **all** scenarios (not a diff) |
| `## REMOVED Requirements` | Header + **Reason** + **Migration** (what replaces it, and the impact on users/data) |
| `## RENAMED Requirements` | `FROM: ### Requirement: Old name [CAP-n]` / `TO: ### Requirement: New name [CAP-n]` |

---

## 3. Phase by phase

### 0. Explore (optional; `ai-explore`)
A no-stakes thinking partner. Read the code, weigh 2–3 options, recommend one. **Write no files.** Use it when the human isn't sure what to build.

### 1. Propose (`ai-propose`), including the discovery interview
1. Run the **discovery interview** (DISCOVERY.md) until the exit criteria are met.
2. Create the `changes/<id>/` files:
   - **proposal.md:** Why (problem, outcome, metric) · What changes (bullets; mark **BREAKING**) · Impact (capabilities, code areas, users, data, APIs) · **User stories with priorities** P1/P2/P3, each with *Independent test* (how it can be demoed alone) · Out of scope · Risk tier · Clarifications log · Open questions
   - **delta specs** for each affected capability
   - **checklists/requirements.md:** the requirement-quality checklist (§4)
3. **Validate:** with the CLI, run `openspec validate` (see `openspec validate --help` for the strict mode in your version). Without the CLI, apply the same checks manually: every requirement has at least one scenario, the delta sections are correctly named, MODIFIED requirements are complete.
4. **R1 fast-forward:** create proposal, deltas **and** tasks.md in one pass (design notes inside the proposal), with a single approval.
5. ⛔ **R2 gate:** the human approves the proposal and deltas.

### 2. Clarify (`ai-clarify`): repeatable, required before the R2 design
- Scan for ambiguity using the discovery categories. Ask **at most 5 questions per round**, each with a recommended option.
- Write each answer into `proposal.md → ## Clarifications → ### Session YYYY-MM-DD` as `- Q: … → A: …`, **and** update the affected requirements and scenarios. Remove the resolved `[NEEDS CLARIFICATION]` markers.
- A resolved question that is a real decision → an ADR.
- Stop when no critical category is Missing or Partial, or when the human says "proceed". Record any remaining items as assumptions.

### 3. Design (`ai-design`): required for R2+
design.md sections:
1. **Technical context:** stack, constraints, performance targets, affected modules (file paths)
2. **Constitution check, pre-design:**

   | Gate | Pass/Fail | Notes |
   |------|-----------|-------|
   | Simplicity | | |
   | Anti-abstraction | | |
   | Integration-first | | |
   | Security-by-default | | |
   | Test-first | | |
   | Project rules / ADRs / learnings | | |

3. **Research and decisions:** each unknown → finding → decision → **ADR link**
4. **Data model:** entities, fields, constraints, indexes; migration (expand → migrate → contract); rollback
5. **Contracts:** endpoints/events with auth, validation, every status code, backward compatibility. **Contract tests** are planned for each.
6. **Key flows** (Mermaid allowed), including the main failure path
7. **Error handling and resilience:** timeouts, retries (idempotent only), idempotency, degradation
8. **Threat model** (SECURITY_GUIDE §2): trust boundaries, assets, STRIDE, abuse cases → mitigations → requirement IDs (add any missing requirements to the deltas)
9. **Observability:** logs (no PII), metrics, audit events
10. **Test strategy:** which layer proves which scenario
11. **Quickstart / validation scenarios:** the manual steps that prove the feature works end to end
12. **Rollout and rollback:** flags, deploy order
13. **Alternatives considered**
14. **Complexity tracking:** every failed gate with its justification and the simpler alternative rejected
15. **Constitution check, post-design:** re-run the gates
- ⛔ **R2 gate:** the human approves the design; its ADRs move from `proposed` to `accepted`.

### 4. Tasks (`ai-breakdown`)
```
## Phase 1: Setup
- [ ] T1 … (files)
## Phase 2: Foundational (blocks all stories)
- [ ] T2 [P] … — ORD-1 — test: "ORD-1 …"
## Phase 3: US1 (P1, MVP) — Independent test: <how to demo>
- [ ] T3 [US1] write failing tests for ORD-3 scenarios
- [ ] T4 [US1] implement … — ORD-3 — files: …
- [ ] T5 [US1] [P] … — ORD-4
  Checkpoint: US1 demoable on its own
## Phase 4: US2 (P2) …
## Phase N: Polish (docs, observability, cleanup, .env.example, flags)
## Coverage: ORD-1 T2 · ORD-3 T3,T4 · ORD-4 T5 …
```
- `[P]` = can run in parallel (different files, no dependency). `[US#]` = belongs to that story.
- Write the tests before the implementation for each story. Keep each task under about 200 lines of diff. Every requirement is covered.
- ⛔ **R2 gate:** the human approves the tasks.

### 5. Analyze (`ai-analyze`): read-only, before building
Cross-check proposal ↔ deltas ↔ design ↔ tasks ↔ constitution. Findings are rated CRITICAL / HIGH / MEDIUM / LOW:
- **Coverage:** requirements with no task, tasks with no requirement, scenarios with no planned test
- **Consistency:** terminology, data model, contracts versus scenarios, story priorities versus task order
- **Ambiguity:** remaining `[NEEDS CLARIFICATION]` markers or vague words
- **Duplication** and conflicting requirements
- **Constitution violations** (always CRITICAL unless justified in complexity tracking)
- **Security:** threat-model mitigations without requirements or tasks

Any CRITICAL finding blocks the build. Propose fixes; don't edit files during the analysis.

### 6. Build (`ai-build`)
- Work phase by phase, P1 story first, task by task.
- For each task: print `T<n> → <req IDs>` → test first → minimum implementation → verify → tick `[x]` → ADRs/lessons → **checkpoint** (resume packet).
- At the end of each story phase: the story demo works on its own (its independent test passes).
- Reality differs from the spec → update the deltas/design and add an ADR; behaviour or scope changes → stop and ask.

### 7. Verify / converge (`ai-verify`)
- For every requirement and scenario in the deltas: find the code and the passing test. Results: **Converged** / **Gap** (missing or partial behaviour) / **Extra** (code that isn't in the spec).
- Gaps → append new tasks to tasks.md (append-only); Extras → remove them or add them to the spec with approval.
- Then run PRODUCTION_READINESS (and SECURITY_REVIEW for R2+).

### 8. Archive (`ai-archive`), once the human confirms the change is merged/deployed
1. Merge the deltas into `openspec/specs/<cap>/spec.md`:
   - ADDED → append
   - MODIFIED → replace the whole requirement (matched by ID/header)
   - REMOVED → delete it, keeping the reason in the archive
   - RENAMED → rename the header
2. Move `changes/<id>/` → `changes/archive/YYYY-MM-DD-<id>/`. With the CLI, use its archive command (check `openspec archive --help`).
3. Move this change's ADRs to `accepted` (or flag them for review), then run `ai-retro`.

---

## 4. Requirement-quality checklist (`checklists/requirements.md`)
Unit tests for the spec itself. Each item is checked by the AI and reviewed by a human:
- [ ] No implementation details (frameworks, tables, libraries)
- [ ] Every requirement has an ID, a SHALL statement and at least one scenario
- [ ] Error, edge and abuse scenarios exist for each story
- [ ] Requirements are testable and unambiguous (no vague adjectives; numbers for NFRs)
- [ ] Stories are prioritised and each is independently testable
- [ ] Out of scope is explicit
- [ ] No critical `[NEEDS CLARIFICATION]` markers remain
- [ ] Terminology matches PROJECT_BRIEF and the existing specs
- [ ] Security, privacy and accessibility needs are stated (or N/A with a reason)
- [ ] Success metric defined

---

## 5. Process by risk tier

| | R0 | R1 | R2 | R3 |
|---|---|---|---|---|
| Discovery | — | short (1 round if gaps) | full interview, until exit criteria | full interview |
| Artifacts | none | proposal + deltas + tasks (fast-forward), design optional | all, including design + threat model | runbook |
| Gates | — | 1 (if more than 3 files / ~100 lines / unclear) | proposal · design · tasks · analyze | human executes |
| Verify | L1 | L2 | L3 + L4 | L5 plan |

**Bugfix:** a `fix-<id>` change containing only a MODIFIED (or ADDED) requirement with the scenario that was missing or wrong, plus the tasks. No design unless R2.
**Refactor:** no spec delta (behaviour is unchanged). Record an ADR if a convention changes.

---

## 6. Anti-patterns
| ❌ | ✅ |
|----|----|
| Coding from the first prompt | Interview → playback → approval |
| Tech in specs | Tech in the design + an ADR |
| Happy-path scenarios only | Error, edge and abuse scenarios |
| One giant story | P1/P2/P3 stories, each independently demoable |
| Editing `specs/` directly during a change | Deltas in `changes/`; merge on archive |
| MODIFIED as a partial diff | The full updated requirement |
| Specs abandoned after release | Archive merges the deltas: `specs/` always shows current behaviour |

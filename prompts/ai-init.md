---
description: One-time bootstrap of a repository. Creates the project memory (brief, decisions, progress, learnings) and openspec/
argument-hint: [optional notes about the project]
---
Bootstrap this repository for the AI Engineering Playbook. $ARGUMENTS

Do not change application code. Only create or extend the files below. **Never overwrite** an existing file: read it, and fill in only what's missing.

1. **Explore (read only):** README, manifests, lockfiles, structure, entry points, test/lint config, CI, env example files (names only, **never read `.env`**), docs. Detect `openspec/` (OpenSpec), `.specify/` (Spec Kit) and the `openspec` CLI (`openspec --version`).
2. **`docs/ai/PROJECT_BRIEF.md`** (`{{PB}}/templates/PROJECT_BRIEF.md`):
   - fill in what the code proves: stack, architecture, conventions, **verified commands** (dev/test/lint/build), environments, auth model
   - mark the unknowns `TODO(human)`: goals, **non-goals**, users, compliance, data classification
   - add the observed gotchas to *Project rules for AI*
   - ask me the product **Stage** (prototype / beta / GA) and record it in §5; keep *Playbook settings* (§11) at the defaults unless I say otherwise
3. **`docs/ai/DECISIONS.md`** (`{{PB}}/templates/DECISIONS.md`): ADR-000 baseline (observed stack and conventions, `accepted`), plus inferred deliberate patterns (`proposed`, `Decided by: AI — pending review (inferred from code)`).
4. **`docs/ai/PROGRESS.md`** (`{{PB}}/templates/PROGRESS.md`): the resume packet ("bootstrapped; no active change"); observed risks and tech debt in the Parking lot (🔴 for security findings, with severity). Unless `production_baseline` is `off`, do a quick pass of `{{PB}}/guides/PRODUCTION_BASELINE.md` for the stage and add each ⛔ gap to the Parking lot (full audit: `ai-launchcheck`).
5. **`docs/ai/LEARNINGS.md`** (`{{PB}}/templates/LEARNINGS.md`): seed lessons from obvious repo gotchas (e.g. "restart both servers"), with evidence.
6. **`openspec/`:**
   - an existing OpenSpec setup → keep it, and add `README.md` only if it's missing
   - a Spec Kit repo → don't create `openspec/`; note it in the brief (see `{{PB}}/guides/OPENSPEC_CLI.md` §6)
   - otherwise: `openspec/README.md` (`{{PB}}/templates/openspec/README.md`) and empty `openspec/specs/` and `openspec/changes/` folders (a `.gitkeep` in each)
   - list the **candidate capabilities** (e.g. orders, auth, menu) in the brief. Baseline specs are written lazily, the first time a change touches a capability
   - if the CLI is installed and there's no `openspec/` yet, ask me whether to run `openspec init`
7. **`.github/pull_request_template.md`:** only if no PR template exists (`{{PB}}/templates/pull_request_template.md`).
8. Run the documented test and lint commands once, if it's safe, and record the results in the brief.
9. Report: the files created, the `TODO(human)` items (non-goals first), the ADRs, the seeded lessons, the candidate capabilities, the top risks and the ⛔ launch-baseline gaps. Suggest: `git add docs/ai openspec .github && git commit -m "chore: bootstrap AI playbook project memory"`.

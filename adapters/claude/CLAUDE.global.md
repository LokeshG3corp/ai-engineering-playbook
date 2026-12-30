# Team AI Engineering Playbook (applies to every project)

@~/.ai-playbook/AGENTS.md

## Claude Code specifics
- The rules above load **once per session** (and Claude Code reloads them after compaction). Keep applying them to every request without re-reading files. Run Intake (AGENTS.md §2) on every request.
- Read `{{PB}}/guides/*` and project files only when a task needs them, not on every prompt.
- **Plain prompts are fine.** For R1+ feature work, run the discovery interview (§3), using the `AskUserQuestion` tool when it's available, then play the plan back, then create the OpenSpec change.
- Playbook library (guides, checklists, templates, prompts): `{{PB}}/`. Project memory lives in each repo: `docs/ai/` (brief, decisions, progress + resume packet, learnings) + `openspec/`.
- Team commands (available in every repo):
  - start and continue: `/ai-init` (bootstrap a repo once), `/ai-resume` (continue, also after switching model or tool), `/ai-task <anything>` (universal entry point)
  - SDD: `/ai-explore` → `/ai-propose` → `/ai-clarify` → `/ai-design` → `/ai-breakdown` → `/ai-analyze` → `/ai-build` → `/ai-verify` → `/ai-archive`
  - memory: `/ai-decide` (ADR), `/ai-learn` (lesson), `/ai-retro` (consolidate and propose improvements), `/ai-handoff`
  - quality: `/ai-review` (run it in a fresh session for independence), `/ai-prodcheck`, `/ai-drift`, `/ai-enforce` (install CI gates in a repo), `/ai-launchcheck` (whole-product launch audit), `/ai-config` (settings and opt-outs), `/ai-sync` (load the rules into an old session and review its earlier work)
  - security: `/ai-threat-model`, `/ai-secaudit`
  - testing: `/ai-testplan`, `/ai-tests`
  - other: `/ai-bugfix`, `/ai-refactor`
- **OpenSpec CLI users:** `/openspec-*` skills may be used for the mechanics. The playbook's gates, ADRs, lessons and security rules still apply (§6).
- Track the tasks in `tasks.md` with the todo list (one todo per `T#`). Plan Mode is fine for R2+, but the change files stay mandatory.
- Project-specific rules live in the repo's `docs/ai/PROJECT_BRIEF.md` → *Project rules for AI*, and in the repo's own CLAUDE.md.

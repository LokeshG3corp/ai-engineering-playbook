# CLAUDE.md

The team's AI engineering operating manual is committed in this repo and applies to every session and every prompt:

@AGENTS.md

## Claude Code specifics
- If the team playbook is installed globally (`~/.ai-playbook`), the same rules load from there as well. That's harmless.
- Plain prompts are fine: R1+ feature work goes through the discovery interview (§3) → plan playback → OpenSpec change.
- Team commands: `/ai-init`, `/ai-resume`, `/ai-task`; SDD `/ai-explore` → `/ai-propose` → `/ai-clarify` → `/ai-design` → `/ai-breakdown` → `/ai-analyze` → `/ai-build` → `/ai-verify` → `/ai-archive`; memory `/ai-decide`, `/ai-learn`, `/ai-retro`, `/ai-handoff`; quality `/ai-review`, `/ai-prodcheck`, `/ai-drift`, `/ai-enforce`, `/ai-launchcheck`, `/ai-config`, `/ai-sync`; security `/ai-threat-model`, `/ai-secaudit`; tests `/ai-testplan`, `/ai-tests`; `/ai-bugfix`, `/ai-refactor`.
- Project memory: `docs/ai/` (brief, **decisions**, progress + resume packet, **learnings**) and `openspec/`. Project rules for AI are in `docs/ai/PROJECT_BRIEF.md`.

## Claude-only project notes
<!-- Repo-specific notes that only Claude needs. -->

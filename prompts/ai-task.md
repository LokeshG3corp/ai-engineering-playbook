---
description: Universal entry point. Runs ANY request through the playbook (intake, discovery, SDD, decisions, lessons, checkpoints)
argument-hint: <describe what you want>
---
Process this request strictly through the AI Engineering Operating Manual (AGENTS.md):

> $ARGUMENTS

1. Session start (§1): resume packet, project memory (bootstrap if missing), active learnings, tooling detection.
2. Run **Intake** (§2) and print the `Intake:` line.
3. Route by type and tier (§4):
   - **feature/change, R1+:** run the **discovery interview** (§3, `{{PB}}/guides/DISCOVERY.md`) → plan playback → then follow `{{PB}}/prompts/ai-propose.md` (R1: fast-forward; R2: full SDD with gates)
   - **R0:** do it, verify L1, one-line report
   - **R3:** don't execute; write a runbook
   - **bugfix / refactor / test / security / review / investigation:** follow the matching `{{PB}}/prompts/ai-*.md` (`ai-bugfix`, `ai-refactor`, `ai-testplan`/`ai-tests`, `ai-secaudit`, `ai-review`, `ai-explore`)
4. Throughout: ADRs (§7), lessons (§8), **a checkpoint after every task** (§9), and the guides on demand (§20).
5. Report in the §18 format.

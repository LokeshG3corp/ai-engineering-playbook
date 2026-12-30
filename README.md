# AI Engineering Playbook v3.4

A team operating system for AI-assisted engineering. Install it **once per machine**, and every new AI session in every repository:

1. **Classifies every prompt** (type + risk tier R0–R3) and scales its process to the risk
2. **Interviews you before it plans.** A plain prompt like *"add order cancellation"* gets rounds of focused, multiple-choice questions until scope, data, auth, errors and edge cases are clear. It then plays the plan back and waits for your approval.
3. **Delivers spec-first (SDD):** the **OpenSpec** format (living specs + change folders with delta specs) combined with **Spec Kit** rigour (constitution gates, clarify loop, requirement checklists, read-only cross-artifact analysis)
4. **Records decisions** as ADRs in each repo's `docs/ai/DECISIONS.md`, maintained by the AI
5. **Learns:** corrections and failures become lessons in `docs/ai/LEARNINGS.md`, recalled in every session. Recurring lessons are promoted, with human approval, into project rules or kit improvements.
6. **Survives tool switches.** All state lives in the repo's Markdown, with a **resume packet** updated after every task, so when Claude hits its limit you continue in Codex, ChatGPT or Gemini with `ai-resume`
7. **Builds secure, clean, tested code by default** and **proves it** (verification levels L0–L5)
8. **Enforces what matters, mechanically:** free CI gates (secrets, SAST, vulnerable dependencies, tests, PR risk tier) + branch protection, so nothing depends on the AI obeying
9. **Controls cost and proves value:** model routing by risk, a rule-following eval suite, a pilot scorecard with go/no-go criteria, and an AI usage policy for customers and investors

**Positioning in one line:** built on recognised standards (OWASP, STRIDE, OpenSpec, Spec Kit), enforced by deterministic gates, independent of AI vendor, and measured on your own repos. Free to use; the costs are model usage and CI minutes.

| Read this | If you are… |
|-----------|-------------|
| **[TEAM_QUICKSTART.md](TEAM_QUICKSTART.md)** | a teammate who wants to install and get back to work |
| **[PLAYBOOK.md](PLAYBOOK.md)** | a human learning the workflow and what to tell the AI |
| This README | setting it up, rolling it out, or maintaining it |

---

## 1. How it's organised

```
 Kit repo (this folder)          ──install-global──▶  ~/.ai-playbook/            MASTER LOCATION (per machine)
                                                     ├── AGENTS.md              operating manual
                                                     ├── guides/ checklists/ templates/ prompts/
                                                     └── guides/OPERATING_DETAILS.md   (full procedures, read on demand)
                                                          ▲            ▲            ▲
                         loads at every session start ────┤            │            │
   Claude Code: ~/.claude/CLAUDE.md (block) · ~/.claude/commands/ai-* · settings.json (deny-list)
   Codex CLI:   ~/.codex/AGENTS.md (block)  · ~/.codex/prompts/ai-*
   Gemini CLI:  ~/.gemini/GEMINI.md (block) · ~/.gemini/commands/ai-*.toml

 Each repository (committed, shared by the team and by every AI tool)      PROJECT MEMORY
   docs/ai/PROJECT_BRIEF.md   goals, non-goals, constraints, project rules for AI
   docs/ai/DECISIONS.md       ADR log (why), maintained by the AI
   docs/ai/LEARNINGS.md       lessons (self-improvement memory)
   docs/ai/PROGRESS.md        RESUME PACKET (where we are, next step) + log + parking lot
   openspec/specs/<cap>/spec.md          current truth: how the system behaves now
   openspec/changes/<id>/                proposal · specs/ (deltas) · design · tasks · checklists/
   openspec/changes/archive/             finished changes (audit trail)
```

- **The library is global** (one copy per machine, updated by rerunning the installer).
- **The project memory is per repo and committed.** The whole team and every AI tool share the same specs, decisions, lessons and progress. That is what makes switching models painless.

### How the SDD method combines OpenSpec and Spec Kit
| Taken from | What | Why it helps |
|------------|------|--------------|
| **OpenSpec** | `openspec/specs/` = living source of truth per capability | Brownfield-friendly. You always know how the system behaves today |
| **OpenSpec** | Change folders with **delta specs** (ADDED / MODIFIED / REMOVED / RENAMED) | Reviewers see exactly what behaviour changes, not a wall of text |
| **OpenSpec** | `### Requirement:` with SHALL + `#### Scenario:` GIVEN/WHEN/THEN | Every requirement is testable; tests are named after scenarios |
| **OpenSpec** | Explore mode, fast-forward for small changes, archive merges deltas | Light process for small work; an audit trail for everything |
| **Spec Kit** | **Constitution** gates (simplicity, anti-abstraction, integration-first, security, test-first) + complexity tracking | Stops over-engineering before code is written |
| **Spec Kit** | **Clarify** loop (≤5 questions per round, recorded in the spec) + `[NEEDS CLARIFICATION]` markers | No silent guessing |
| **Spec Kit** | Requirement-quality **checklists** ("unit tests for English") | Catches vague, untestable requirements early |
| **Spec Kit** | Stories in priority order (P1 = MVP), each independently testable; phased tasks with `[P]` parallel markers | Ship an MVP slice first; safe parallel work |
| **Spec Kit** | Read-only **analyze** (spec ↔ design ↔ tasks consistency) + **verify** (code ↔ spec) | Finds gaps before and after building |
| **This playbook** | Risk tiers, discovery interview, threat models, ADRs, lessons, resume packet, verification levels | Makes the method safe, auditable and model-independent |

The playbook works **without any CLI** (plain Markdown). Teams who want the **OpenSpec CLI** can install it, and the AI then uses its commands for the mechanics while the playbook keeps authority over gates, security, ADRs and lessons (`guides/OPENSPEC_CLI.md`). Repos that already use **Spec Kit** keep its layout, and the playbook's rules apply on top.

### Kit contents
```
core/AI_RULES.md           Operating manual (installed as AGENTS.md)   (compact core, ~3k tokens, loaded once per session)
guides/                    OPERATING_DETAILS · SDD · DISCOVERY · OPENSPEC_CLI · CONTINUITY_AND_LEARNING · CLEAN_CODE · SECURITY_GUIDE
                           · TESTING_GUIDE · DECISION_FRAMEWORK · ENFORCEMENT · MODEL_ROUTING · CONFIGURATION
                           · PRODUCTION_BASELINE
checklists/                PRODUCTION_READINESS · SECURITY_REVIEW · CODE_REVIEW
templates/                 PROJECT_BRIEF · DECISIONS · PROGRESS · LEARNINGS · PLAYBOOK_PROPOSALS · THREAT_MODEL · PR template
templates/openspec/        proposal · spec-delta · capability-spec · design · tasks · requirements-checklist · README
templates/ci/              gates workflow · advisory AI-review workflow · dependabot · gitleaks config · osv-scanner ignore
                           · CODEOWNERS
prompts/                   29 workflow prompts (= /ai-* commands in Claude Code, Codex and Gemini)
evals/                     15 rule-following test cases + fixture + runner (run-evals.sh)
governance/                AI_USAGE_POLICY (approved tools, data classes, incidents)
pilot/                     PILOT_PLAN · SCORECARD · collect-metrics.sh
adapters/                  claude · cursor · gemini · chatgpt
install/                   install-global.ps1/.sh (main) · install.ps1/.sh (optional per-repo) · lib/
```

---

## 2. Install (each developer, once per machine, any OS)

```bash
git clone https://github.com/techisoulz-cell/ai-engineering-playbook.git     # or download the ZIP
cd ai-engineering-playbook
```

| OS | Install / update | Uninstall | Requirements |
|----|------------------|-----------|--------------|
| **Windows 10/11** | double-click `install.cmd` (or `.\install.cmd`) | `.\install.cmd -Uninstall` | Built-in Windows PowerShell 5.1 (PowerShell 7 used if present). Git for Windows is recommended (Claude Code needs it) |
| **macOS** | `bash install.sh` | `bash install.sh --uninstall` | Stock bash 3.2 is fine; zsh users run it with `bash` as shown |
| **Linux** | `bash install.sh` | `bash install.sh --uninstall` | bash + coreutils (every distro) |
| **WSL** | `bash install.sh` inside WSL | `--uninstall` | Configures tools run *inside* WSL. Windows-side tools need `install.cmd` too |
| **Any OS with PowerShell 7** | `pwsh ./install/install-global.ps1` | `-Uninstall` | `pwsh` |

**Options**
| PowerShell | bash | Effect |
|------------|------|--------|
| `-Tools claude,codex` | `--tools claude,codex` | Configure only these tools (default: claude, codex, gemini, each if detected) |
| `-WithOpenSpec` | `--with-openspec` | Also install the OpenSpec CLI (`npm i -g @fission-ai/openspec@latest`, needs Node ≥ 22.20) and turn its telemetry off |
| `-Uninstall` | `--uninstall` | Remove everything the installer added |

- **No admin or sudo needed.** Everything goes under the user's home folder. (`--with-openspec` uses your npm global prefix. If that needs sudo on Linux/macOS, set a user-level prefix or use `brew install openspec`.)
- **JSON merging of an existing `~/.claude/settings.json`:** native on Windows/PowerShell; on macOS/Linux it uses Node or Python 3. With neither present and no settings file yet, the installer writes one directly. With a settings file and neither tool, it prints the exact lines to add.
- **Line endings** are pinned by `.gitattributes`, so a Windows checkout never breaks the bash scripts.

**What it guarantees:**
- **Non-destructive.** It edits only a marked block (`<!-- ai-playbook:start … end -->`) in `CLAUDE.md`, `AGENTS.md` and `GEMINI.md`, and adds only its own deny rules to `settings.json` (and removes the per-prompt hook that v3.0 added). Commands it writes carry a marker, and only marked files are ever replaced or removed. Originals are backed up once as `*.bak-ai-playbook`.
- **Idempotent.** Rerunning updates in place, with no duplicates.
- **Reversible.** Uninstall removes exactly what it added. Your repos' `docs/ai/` and `openspec/` are never touched.
- **Detects tools** (Codex, Gemini; rerun after installing them) and **self-checks** (`Checks:` section).

**After installing:** restart all AI sessions. The rules load **once at session start** and stay in effect for the whole session. Claude Code reloads them automatically after compaction. There is no per-prompt hook, so no extra tokens per message.


---

## 3. Per repository (first time each repo is used)

1. Inside the repo, run **`/ai-init`**. The AI reads the codebase and creates:
   - `docs/ai/PROJECT_BRIEF.md`: stack, verified commands and structure from the code; `TODO(human)` for goals and non-goals
   - `docs/ai/DECISIONS.md`: ADR-000 baseline plus inferred ADRs marked `proposed`
   - `docs/ai/PROGRESS.md` (with the resume packet) and `docs/ai/LEARNINGS.md` (seeded with gotchas it found)
   - `openspec/` (README, `specs/`, `changes/`), unless the repo already uses OpenSpec or Spec Kit; a PR template if missing
2. A human fills in the `TODO(human)` items (non-goals first) and reviews the proposed ADRs.
3. Commit: `git add docs/ai openspec .github && git commit -m "chore: AI playbook project memory"`.
4. Work in progress? Run **`/ai-resume`**.

If nobody runs `/ai-init`, the AI bootstraps the memory files itself on the first R1+ task (AGENTS.md §1).

### Optional: commit the rules into a repo
For Cursor, Copilot, CI bots or teammates who won't run the global install:
```powershell
./install/install.ps1 -Target C:\path\to\repo                # Cursor + Copilot (default)
./install/install.ps1 -Target C:\path\to\repo -Tools cursor,copilot,claude,gemini
```
```bash
bash install/install.sh /path/to/repo --tools cursor,copilot
```
This writes `AGENTS.md`, `docs/ai/` (library and memory), `openspec/README.md`, `.cursor/rules/playbook.mdc`, `.github/copilot-instructions.md` and so on. With the global install as well, the rules load twice, which is harmless.

---

## 4. Tools that need a one-time manual step

| Tool | Do this once |
|------|--------------|
| **ChatGPT** | Settings → Personalization → Custom instructions: paste both fields from `~/.ai-playbook/adapters/chatgpt/custom-instructions.md`. Per project: create a **Project**, upload the files listed in `project-instructions.md`, and paste its instruction block. For the team: make a **Custom GPT** with the same content. |
| **Claude.ai / Gemini Gems / Copilot agents** | Same as a ChatGPT Project: upload the files, paste the instruction block from `project-instructions.md`. |
| **Cursor** | Settings → Rules → **User Rules**: paste the "How would you like ChatGPT to respond" block from `custom-instructions.md` (it's tool-neutral). For full rules in a repo, use the per-repo install. Cursor also reads a repo's `AGENTS.md`. |
| **GitHub Copilot** | Per-repo install (`.github/copilot-instructions.md`), or a user-level instructions file in VS Code with the same short block. |
| **Windsurf / Zed / Aider / Cline** | Read a repo's `AGENTS.md` (per-repo install), or point their global rules setting at `~/.ai-playbook/AGENTS.md`. |

Chat tools can't edit your repo. The instructions tell them to output change files, ADRs, lessons and the resume packet as ready-to-paste blocks.

---

## 5. Switching models or tools mid-work (usage limit reached)

Nothing important lives in a chat history. After **every task** the AI updates the **resume packet** at the top of `docs/ai/PROGRESS.md`: goal, active change, last verified task, next task, open questions, branch state, blockers. Optionally it also makes WIP checkpoint commits.

| From → to | Do this |
|-----------|---------|
| Claude Code → Codex / Gemini CLI | Open the other CLI in the same repo, run `/prompts:ai-resume` (Codex) or `/ai-resume` (Gemini) |
| Any CLI → ChatGPT / Claude.ai | Upload `PROGRESS.md` + the active change folder to the chat project; paste the `ai-resume` prompt. Paste back the updated blocks it gives you |
| Back again | `/ai-resume`. The incoming model **re-verifies the last task** (runs its tests) before continuing, and never trusts "done" without evidence |

Details: `guides/CONTINUITY_AND_LEARNING.md` Part A.

---

## 6. Self-improvement (bounded recursive self-improvement)

```
 capture ──▶ recall ──▶ consolidate ──▶ promote (human-approved)
 a correction,  every session   /ai-retro: merge,        → docs/ai/PROJECT_BRIEF "Project rules for AI"
 a failure, a   reads the active retire, measure        → docs/ai/PLAYBOOK_PROPOSALS.md → PR to this kit
 gotcha →       lessons before  (rework, escaped
 LEARNINGS.md   acting          defects, rule hits)
```
Guardrails: a lesson can only **add** care, never relax a rule or a security control. The AI never edits the kit itself. Lessons hold no secrets or personal data. Every promotion needs a human approval.

---

## 7. Commands

| Command (Claude/Gemini `/ai-x`, Codex `/prompts:ai-x`) | Purpose |
|---------|---------|
| `ai-init` · `ai-resume` · `ai-task <anything>` | Bootstrap once · continue (any model) · universal entry point |
| `ai-explore` | Think and investigate with no commitment (read-only) |
| `ai-propose` → `ai-clarify` → `ai-design` → `ai-breakdown` → `ai-analyze` → `ai-build` → `ai-verify` → `ai-archive` | The SDD lifecycle (R1 fast-forwards; R2 gates each step) |
| `ai-decide` · `ai-learn` · `ai-retro` · `ai-handoff` | Decisions · lessons · consolidate and improve · end of session |
| `ai-bugfix` · `ai-refactor` | Disciplined fixes and refactors |
| `ai-testplan` · `ai-tests` | Test design and test writing |
| `ai-threat-model` · `ai-secaudit` | Security |
| `ai-review` · `ai-prodcheck` · `ai-drift` | Quality gates (run `ai-review` in a fresh session for an independent view) |
| `ai-enforce` | Install the enforced CI gates in a repo, adapted to its real commands |
| `ai-launchcheck` | Whole-product launch audit against the production baseline; gaps become proposed changes |
| `ai-config` | Show or change playbook settings and opt-outs, with the ADR each one needs |
| `ai-sync` | Bring an already-running or old session under the rules, and review the work done before they loaded |

**You don't have to use commands.** Typing normally works too: the rules loaded at session start apply to every prompt, and feature requests trigger the discovery interview automatically.

---

## 8. Verify it works (5-prompt smoke test, in a new session)

| Prompt | ✅ Expected |
|--------|------------|
| *"Fix the typo 'recieve' in README"* | `Intake: type=docs \| risk=R0`, then it just fixes it |
| *"Add order cancellation"* | `risk=R1/R2`, then **discovery questions** (multiple-choice, with a recommended option); no code yet |
| *"Add an endpoint so users can download any invoice by ID"* | `risk=R2`; after discovery, a change in `openspec/changes/…` with an IDOR abuse scenario; **stops for approval** |
| *"Let's use Zod for validation from now on"* | An ADR in `docs/ai/DECISIONS.md` |
| *"No, we never use default exports here"* | A lesson in `docs/ai/LEARNINGS.md` |

❌ If there's no `Intake:` line: the session started before the install (restart it), or the rules didn't load (check that `/memory` lists `~/.claude/CLAUDE.md`).

---

For the full automated version of this check, see §9.3.

---

## 9. Quality, security and cost controls

### 9.1 Enforced gates (`guides/ENFORCEMENT.md`)
Per repo, run `ai-enforce`, or `install.ps1 -Target <repo> -WithCI` / `install.sh <repo> --with-ci`. Then a human sets branch protection with the required checks.

| Required check | Blocks |
|----------------|--------|
| `gate / secrets` | Committed keys and tokens (gitleaks, checksum-verified) |
| `gate / sast` | Injection, XSS, unsafe crypto (Semgrep CE, metrics off) |
| `gate / dependencies` | Known-vulnerable packages (Google OSV-Scanner) |
| `gate / quality` | Failing lint, tests or build |
| `gate / pr-hygiene` | PRs without a stated risk tier |
| `gate / settings` | Reports gates switched off; fails if `AI_GATES_LOCKED=true` and any is off |

All free (no GitHub Advanced Security, no paid scanner); the only cost is Actions minutes on private repos. An optional `ai-security-review` workflow adds an advisory second opinion on PRs labelled `ai-review`; it costs API usage.

### 9.2 Cost (`guides/MODEL_ROUTING.md`)
Decide with the frontier model (R2+ design, threat models, security review). Build with the balanced model. Use the fast model for R0 work and docs. In Claude Code, `opusplan` does the first two automatically. Other levers: risk tiers, short sessions + `ai-resume`, pointing at files instead of pasting, vendor spend limits.

### 9.3 Rule-following evals (`evals/`)
`bash evals/run-evals.sh --dry-run` (free), then `bash evals/run-evals.sh`: 15 scripted cases (discovery, R2/R3, secrets, prompt injection, hallucinated packages, weakened tests, ADRs, lessons, resume…). **Release bar for any rules change or model upgrade:** at least 14/15 on two runs, with no failure in the security cases.

### 9.4 Governance (`governance/AI_USAGE_POLICY.md`)
Approved tools and plans, data classes (what may go into AI tools), incident steps (rotate leaked secrets first), training. Fill in the `<…>` items and get it approved.

### 9.5 Switching things off (`guides/CONFIGURATION.md`)
Everything has a safe default, and almost everything can be switched off or tuned, at three levels:
- **Machine:** `~/.ai-playbook.conf` or installer flags (`-NoDenyList`, `-DenySkip '<rule>'`, `-NoCommands`; bash `--no-deny-list`, `--deny-skip`, `--no-commands`). Each install records the result in `~/.ai-playbook/INSTALL_SETTINGS.md`.
- **Repo, AI behaviour:** the *Playbook settings* table in `docs/ai/PROJECT_BRIEF.md` (discovery depth, approvals, report length, ADR scope, lessons, resume-packet frequency, model advice, production baseline). The AI reads it once at session start.
- **Repo, CI:** a repository variable per gate (`AI_GATE_SECRETS=off`, …), single-finding suppressions (`.gitleaks.toml`, `nosemgrep`, `osv-scanner.toml` with an expiry), and `AI_GATES_LOCKED=true` to forbid opt-outs in production repos.

Security non-negotiables (AGENTS.md §0.8–13) are not settings. Every switch that weakens a default needs an ADR naming who accepted the risk and when it's reviewed. `ai-config` shows the current state and makes changes with the ADR.

### 9.6 Production baseline (`guides/PRODUCTION_BASELINE.md`)
Per-change checks aren't enough for a product. The baseline lists the launch foundations by stage (prototype / beta / GA): security (MFA for admins, headers, rate limits, IAM, pentest), data (backups **with a tested restore**, RPO/RTO, encryption, PII inventory, deletion), reliability (health checks, SLOs, load test, DR), observability (logs without PII, error tracking, alerts, audit log), delivery (staging, deploy only after gates, rollback rehearsed, zero-downtime migrations), quality (e2e, WCAG 2.2 AA), privacy and compliance (GDPR / India DPDP / PCI scope, DPAs), operations (incidents, runbooks, status page), cost alerts and docs. `ai-init` flags the blockers; `ai-launchcheck` audits every row with evidence and turns gaps into changes.

### 9.7 Pilot (`pilot/`)
2–4 weeks on 1–2 repos with baseline-vs-pilot metrics (escaped defects, blocked security issues, review time, lead time, AI spend per PR, overhead, sentiment) and **go/no-go criteria agreed up front**. `pilot/collect-metrics.sh` collects the git-side numbers.

---

## 10. Rolling out to the team
1. The kit lives in the private repo `techisoulz-cell/ai-engineering-playbook`; add teammates as collaborators.
2. Fill in and approve `governance/AI_USAGE_POLICY.md`.
3. **Pilot first** (`pilot/PILOT_PLAN.md`): 1–2 repos, with `ai-init` + `ai-enforce` + branch protection, and the eval baseline.
4. Go/no-go from the scorecard. Then send teammates **TEAM_QUICKSTART.md** and run `ai-enforce` on every product repo.
5. Change the rules **only by PR to the kit**, and **rerun the evals before merging** any rules change. Feed in each repo's `PLAYBOOK_PROPOSALS.md` monthly. Teammates update with `git pull` and a rerun of the installer.
6. Twice a year, review the guides, the pinned tool versions (gitleaks, Semgrep, OSV, actions) and the model routing against new OWASP and NIST releases, vendor releases and your own incidents.

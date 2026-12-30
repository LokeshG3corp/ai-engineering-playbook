# OpenSpec CLI mode (AI and human reference)

> For teammates who use the **OpenSpec CLI** (`@fission-ai/openspec`; v2.x at the time of writing), and for repos that already use **Spec Kit**.
> The playbook's file formats are OpenSpec-compatible, so work moves freely between CLI and non-CLI teammates.

---

## 1. Division of authority

| Concern | Owner |
|---------|-------|
| File layout, delta format, validation, archive mechanics | **OpenSpec** (CLI and its skills) |
| Intake, risk tiers, discovery interview, clarify/analyze, approval gates, constitution, threat model, security, ADRs, learnings, checkpoints, verification levels | **This playbook** (AGENTS.md) |
| Conflicts | **AGENTS.md wins.** Example: OpenSpec allows fluid phases with no gates; the playbook still enforces R2 approval gates |

OpenSpec writes its own instruction and skill files (for example `openspec/AGENTS.md` or tool skill folders). Treat them as **reference**; they rank below AGENTS.md.

---

## 2. Install (human, once per machine)

Pick one. **Avoid piped installers** unless your team policy allows them (AGENTS.md §17.4):
```bash
npm install -g @fission-ai/openspec@latest     # needs Node.js 22.20+ (check: node -v)
brew install openspec                          # macOS/Linux with Homebrew
```
Or let the playbook installer do it: `install.cmd -WithOpenSpec` (Windows) / `bash install.sh --with-openspec` (macOS/Linux).

Then, in each repo: `openspec init`, and select your AI tools when prompted.

**Telemetry:** OpenSpec sends anonymous usage stats by default (command names and version only, per its README). Team default: **opt out.**
```bash
openspec config set telemetry.enabled false     # or set OPENSPEC_TELEMETRY=0 / DO_NOT_TRACK=1
```

**Update:** `npm install -g @fission-ai/openspec@latest` (or `brew upgrade openspec`), then `openspec update` in repos that commit the skills.

---

## 3. Mapping: playbook phase ↔ OpenSpec 2.x

| Playbook phase | Playbook prompt | OpenSpec skill (default profile **bold**; others need `openspec config profile` → expanded) | AI rule |
|---|---|---|---|
| Explore | `ai-explore` | **`/openspec-explore`** | Either. No files written |
| Discovery interview | (inside `ai-propose`) | — | **Always the playbook's interview** (DISCOVERY.md) before proposing |
| Propose | `ai-propose` | **`/openspec-propose`** · `openspec-new-change` · `openspec-continue-change` · `openspec-ff-change` | Use the skill or CLI to scaffold, then enrich the files to playbook standard (priorities, IDs, abuse scenarios, Clarifications, requirement checklist) |
| Validate | (inside `ai-propose`) | `openspec validate …` | Run it whenever deltas change. Must pass before an approval request. See `openspec validate --help` |
| Clarify | `ai-clarify` | — | Playbook only |
| Design | `ai-design` | design.md (created by propose) | Enrich with constitution gates + threat model |
| Tasks | `ai-breakdown` | tasks.md (created by propose) | Restructure into phases, `[P]`, `[US#]`, requirement IDs |
| Analyze | `ai-analyze` | — | Playbook only |
| Build | `ai-build` | **`/openspec-apply-change`** | Either, **plus** playbook checkpoints, ADRs, lessons and verification per task |
| Verify | `ai-verify` | `openspec-verify-change` | Either, then playbook PRODUCTION_READINESS / SECURITY_REVIEW |
| Archive | `ai-archive` | **`/openspec-archive-change`** · `openspec archive …` | Only after a human confirms merge/deploy |
| Onboard / list / show | `ai-resume` | `openspec list`, `openspec show <id>`, `openspec-onboard` | Read-only helpers |

> In Codex, skills are invoked as `$openspec-propose` and so on. `openspec init` prints the exact form for each selected tool.
> **Never assume flags or subcommands.** Run `openspec --help` / `openspec <cmd> --help` first. Command names can change between major versions (1.x used `/opsx:*`).

---

## 4. CLI workflow example (R2)
```
/ai-propose add-order-cancellation
  → AI runs the discovery interview (playbook)
  → AI scaffolds with the CLI/skill, then enriches proposal/deltas
  → openspec validate add-order-cancellation   (check --help for strict mode)   ✓
  ⛔ human approves proposal
/ai-clarify  →  /ai-design (gates + threat model) ⛔  →  /ai-breakdown ⛔  →  /ai-analyze (no CRITICAL)
/ai-build    (or /openspec-apply-change, with playbook checkpoints per task)
/ai-verify   →  PR merged/deployed  →  /ai-archive (uses openspec archive)  →  /ai-retro
```

---

## 5. Without the CLI
Everything works manually. The AI creates and edits the same files, runs the validation checks by reading (SDD.md §3.1), and performs the archive merge itself (SDD.md §3.8). A teammate with the CLI can pick up the same `openspec/` folder at any time.

---

## 6. Repos that already use Spec Kit
If the repo has `.specify/` and `specs/NNN-*/`:
- Keep that layout. Use `/speckit.*` (or `/speckit-*`) commands if they're installed: `constitution`, `specify`, `clarify`, `plan`, `checklist`, `tasks`, `analyze`, `implement`, `converge`.
- Map: Spec Kit `memory/constitution.md` = read together with AGENTS.md §0 (AGENTS.md wins on conflict) · `spec.md` = proposal + requirements · `plan.md` = design.md · `tasks.md` = tasks.md.
- Apply all the playbook rules on top: intake, discovery, gates, security, ADRs, learnings, checkpoints.
- Migrating from Spec Kit to OpenSpec needs an ADR and human approval. Never do it silently.

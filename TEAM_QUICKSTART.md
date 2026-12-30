# Team Quickstart: install once, then resume your work

> About 5 minutes. After this, **every new AI session on your machine, in every repo,** follows the team playbook automatically: intake → questions until the plan is clear → spec → secure, tested, verified code, with decisions and lessons recorded.

---

## Step 1: Install (once per machine, any OS)

First get the kit: `git clone https://github.com/techisoulz-cell/ai-engineering-playbook.git` (or download it as a ZIP and unzip it).

| Your OS | Run this inside the kit folder |
|---------|--------------------------------|
| **Windows 10/11** | Double-click **`install.cmd`**, or in a terminal: `.\install.cmd` |
| **macOS** (Intel or Apple Silicon) | `bash install.sh` |
| **Linux** (Ubuntu, Debian, Fedora, Arch, …) | `bash install.sh` |
| **WSL** | `bash install.sh` inside WSL. This configures the AI tools you run *inside* WSL. Run `install.cmd` on the Windows side too if you also use them there. |
| **PowerShell 7 on any OS** | `pwsh ./install/install-global.ps1` |

**Want the OpenSpec CLI too?** (optional; needs Node ≥ 22.20) Add `-WithOpenSpec` (Windows: `.\install.cmd -WithOpenSpec`) or `--with-openspec` (`bash install.sh --with-openspec`).

All `Checks:` at the end should say `[ok]`. No admin or sudo rights are needed: everything goes into your user folder.

What it set up:
| Where | What |
|-------|------|
| `~/.ai-playbook/` | The playbook library: rules, guides, checklists, templates, prompts |
| `~/.claude/CLAUDE.md` + `~/.claude/commands/ai-*` | Rules in every Claude Code session + `/ai-*` commands (your own content is kept) |
| `~/.claude/settings.json` | A secret/destructive-command deny-list (your settings are kept). The rules load once per session, with no per-prompt hook |
| `~/.codex/…`, `~/.gemini/…` | The same rules and commands for Codex and Gemini CLI, if they're installed |

---

## Step 2: Restart your AI sessions

Rules load when a session **starts**, so close every open Claude Code / Codex / Gemini session and start a new one.

In Claude Code, check:
- `/memory` lists `~/.claude/CLAUDE.md`
- typing `/ai-` lists the team commands

---

## Step 3: Resume your work (in each repo)

```
cd <your repo>
claude          # or: codex / gemini
```

| Situation | Type |
|-----------|------|
| First time in this repo with the playbook | `/ai-init`: creates `docs/ai/` (brief, decisions, progress, learnings) and `openspec/` from the existing code |
| You were in the middle of something | `/ai-resume`: reads the resume packet and your branch, rebuilds a spec if needed, and gives the next step |
| New feature | **Just describe it.** The AI asks you questions until the plan is solid, shows you the plan, and builds after you approve. (Or step by step: `/ai-propose` → `/ai-design` → `/ai-breakdown` → `/ai-build`) |
| Bug | `/ai-bugfix <what's wrong, repro, expected>` |
| Repo has no CI gates yet | `/ai-enforce` once (a lead then turns on branch protection) |
| Getting ready to launch | `/ai-launchcheck`: audits the whole product (backups, monitoring, rollback, privacy…) and lists the blockers |
| A session was already open when you installed or updated | Restart it (best), or run `/ai-sync` to load the rules and review what it did before. |
| Need to switch something off | `/ai-config`: shows the settings and records the decision. Details: `guides/CONFIGURATION.md` |
| You corrected the AI | It records a lesson automatically; `/ai-learn <lesson>` to add one yourself |
| Ending the day | `/ai-handoff` |

Then **commit the project memory** so your teammates and every AI tool share it:
```bash
git add docs/ai openspec .github/pull_request_template.md
git commit -m "chore: AI playbook project memory"
```

Fill in the `TODO(human)` items in `docs/ai/PROJECT_BRIEF.md` (above all **non-goals**), and review any ADRs marked `proposed` in `docs/ai/DECISIONS.md`.

---

## Hit your usage limit? Switch tools without losing anything

The AI updates the **resume packet** in `docs/ai/PROGRESS.md` after every task. Open the other tool in the same repo and run **`ai-resume`**:
- Codex: `/prompts:ai-resume`
- Gemini CLI: `/ai-resume`
- ChatGPT / Claude.ai: upload `PROGRESS.md` + the change folder, and paste `~/.ai-playbook/prompts/ai-resume.md`

The new model re-checks the last finished task, then continues from the exact next step.

---

## What you'll see from now on
- **Every task reply starts with** `Intake: type=… | risk=R0–R3 …`. If it's wrong, correct it.
- **Feature requests start with questions** (≤5 at a time, each with a recommended answer). Answer them, or reply "use your recommendations".
- **R2 work (auth, payments, personal data, schema, uploads, infra, dependencies)** stops for your approval at proposal, design and tasks.
- **`docs/ai/DECISIONS.md` and `docs/ai/LEARNINGS.md` grow by themselves.** You review the `proposed` ADRs and promote recurring lessons via `/ai-retro`.
- **Reports end with a verification level** (L0–L5). L0 means not verified.

## Update / uninstall
- **Update:** `git pull` in the kit folder, then rerun the install command. It's safe to rerun.
- **Uninstall:** `.\install.cmd -Uninstall` (Windows) or `bash install.sh --uninstall` (macOS/Linux). Your own settings and your repos' `docs/ai`/`openspec` are kept.

## ChatGPT, Cursor, Copilot, Claude.ai
These tools don't read user-level files, so set them up once by hand. See **README §4**.

**Full guide for humans:** `PLAYBOOK.md`

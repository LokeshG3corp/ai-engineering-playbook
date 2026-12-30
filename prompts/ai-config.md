---
description: Show or change playbook settings and opt-outs (AI behaviour, CI gates, installer), recording the ADR each one needs
argument-hint: [blank = show settings | e.g. "discovery short", "turn off the sast gate"]
---
Playbook configuration request: $ARGUMENTS

Use `{{PB}}/guides/CONFIGURATION.md` as the only source of valid switches. Never invent a setting.

**If the request is empty:** list the current state and stop:
- *Playbook settings* from `docs/ai/PROJECT_BRIEF.md` §11 (non-default values highlighted);
- `{{PB}}/INSTALL_SETTINGS.md` if it exists;
- CI switches you can see (workflow `vars.AI_GATE_*` usage; the variables themselves live in GitHub settings, so say if you can't see them) and suppressions (`.gitleaks.toml` allowlists, `nosemgrep` comments, `osv-scanner.toml`);
- every non-default item **without an ADR**, or with an expired review date.

**If it asks for a change:**
1. Find the switch in CONFIGURATION.md. If it is a §0.8–13 rule, refuse to treat it as a setting: explain the risk, offer the safe alternative and the time-boxed exception route (ADR with *Risk accepted by*, scope, expiry, explicit confirmation).
2. State what is lost, the risk, and whether an ADR is required. For anything that weakens security (deny-list, a gate, a suppression), ask me to confirm and to name who accepts the risk and the review date.
3. Apply it where it lives:
   - **Brief setting:** edit the *Playbook settings* table.
   - **Suppression file** (`.gitleaks.toml`, `osv-scanner.toml`, `.semgrepignore`): these are protected (AGENTS.md §16), so show the exact diff and apply it only after my explicit approval.
   - **Installer or GitHub setting** (`~/.ai-playbook.conf`, flags, repository variables, branch protection): don't change it yourself; give me the exact line or click path.
4. Record the ADR (`proposed`, with *Risk accepted by* if I named someone) and add a PROGRESS log line. Report what changed and how to undo it.

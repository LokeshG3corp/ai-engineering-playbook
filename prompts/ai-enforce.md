---
description: Install the enforced CI gates (secrets, SAST, dependencies, quality, PR hygiene) into this repo, adapted to its real commands
argument-hint: [optional: "with ai-review" to add the advisory AI security review]
---
Set up the playbook's enforced merge gates in this repository. $ARGUMENTS

Load `{{PB}}/guides/ENFORCEMENT.md`. This is an `infra` task at tier **R2**: show the plan and get my approval before writing files.

1. **Inspect (read only):**
   - existing `.github/workflows/*`, `.github/dependabot.yml`, `.github/CODEOWNERS`, `.gitleaks.toml`
   - the package managers and lockfiles, monorepo layout and verified commands in `docs/ai/PROJECT_BRIEF.md`
   - the default branch name
2. **Plan:**
   - which templates from `{{PB}}/templates/ci/` to add
   - how the `quality` job will run **this repo's real** lint, test and build commands (e.g. per package: `client/`, `server/`), using commands verified in the brief; ask me if any are unknown
   - the dependabot ecosystems and directories
   - the CODEOWNERS paths
   - conflicts with existing workflows
3. **After approval, write:**
   - `.github/workflows/ai-playbook-gates.yml`: adapt only the `quality` job and the branch names. **Keep every pinned SHA and version, `--error` and `fail-on-vuln: true`.**
   - `.github/dependabot.yml` (adapted), `.gitleaks.toml` (no allowlist entries unless I approve each one with a reason)
   - `.github/CODEOWNERS` with `TODO(human)` handles
   - only if requested: `.github/workflows/ai-playbook-ai-review.yml`
4. **Never overwrite** existing files. Show a merge proposal instead.
5. **Run locally what you can:** the quality commands, plus `gitleaks`/`semgrep` only if already installed. Don't install tools globally without asking.
6. **ADR:** "Enforced CI gates adopted", listing the tools, versions and exceptions.
7. Report, ending with a **human checklist** copied from ENFORCEMENT.md §3 (branch protection, required checks, secret scanning / push protection, Actions approval for outside collaborators, the `CLAUDE_API_KEY` secret if ai-review is used). Also warn: the first full-history secrets scan may find old leaks, and they must be rotated first.

# Enforcement: gates the AI cannot skip

> The rules in AGENTS.md shape what the AI *tries* to do. This guide makes the important parts **mechanical**, so a slipped rule, a rushed reviewer or a different AI tool can't merge leaked secrets, known-vulnerable dependencies or failing code. Set it up once per repo with the `ai-enforce` prompt (or `install.ps1 -WithCI` / `install.sh --with-ci`).

## 1. What gets enforced

| Gate (required check) | Tool | Blocks | Cost |
|------|------|--------|------|
| `gate / secrets` | gitleaks CLI 8.30.1 (MIT; binary checksum-verified) | API keys, tokens, passwords, private keys in the PR's commits | Free |
| `gate / sast` | Semgrep Community Edition 1.190.0, `p/default` rules, metrics off | Injection, XSS, insecure crypto, dangerous APIs | Free |
| `gate / dependencies` | Google OSV-Scanner (reusable workflow v2.8.1) | Newly introduced known-vulnerable packages | Free |
| `gate / quality` | The repo's own lint, test and build commands | Broken builds, failing or removed tests | Runner minutes |
| `gate / pr-hygiene` | Shell check of the PR template | PRs with no stated risk tier | Free |
| `gate / settings` | Always runs | Nothing by default; lists gates switched off, and fails when `AI_GATES_LOCKED=true` and any gate is off | Free |
| Dependabot | GitHub | Stale, vulnerable dependencies and actions (opens PRs) | Free |
| *Advisory:* `ai-security-review` | Anthropic `claude-code-security-review` (optional) | Nothing: it comments a second opinion on PRs labelled `ai-review` | API usage per run |

**Cost notes**
- None of this needs GitHub Advanced Security. OSV's SARIF upload is off because Code Scanning on private repos is a paid add-on. If you buy it, set `upload-sarif: true` and consider CodeQL.
- Private repos use GitHub Actions minutes (a free monthly allowance, then paid). The gates typically run for a few minutes per PR.
- Semgrep CE has **no secrets scanner** (that's a paid Semgrep product), which is why gitleaks covers secrets.

## 2. Install into a repo
- **AI-guided (recommended):** run `ai-enforce`. It copies the templates, wires the quality job to the repo's verified commands, checks that nothing conflicts with existing workflows, and lists the settings a human must click.
- **Installer:** `./install/install.ps1 -Target <repo> -WithCI` or `bash install/install.sh <repo> --with-ci`. Existing files are never overwritten.
- **By hand:** copy from `{{PB}}/templates/ci/`:
  - `github/workflows/*.yml` → `.github/workflows/`
  - `github/dependabot.yml` → `.github/dependabot.yml`
  - `gitleaks.toml` → `.gitleaks.toml`
  - `github/CODEOWNERS` → `.github/CODEOWNERS` (replace the handles)

**First run:** on a push to `main`, the secrets gate scans the **whole history**, and old leaks will fail it. For each finding:
1. **Rotate the secret first** (assume it's compromised).
2. Then remove or allowlist it with a reason and an ADR.

Never "fix" a leak by allowlisting a live secret.

## 3. Branch protection: what a human must set (Settings → Rules → Rulesets, or Branches)
On the default branch:
- [ ] Require a pull request before merging; at least **1 approval** (2 for R2+ by team rule); dismiss stale approvals on new commits
- [ ] **Require status checks to pass:** `gate / secrets`, `gate / sast`, `gate / dependencies`, `gate / quality`, `gate / pr-hygiene`, `gate / settings`; require branches to be up to date
- [ ] Require review from **Code Owners** (with `.github/CODEOWNERS` for auth, payments, migrations, CI and infra)
- [ ] Block force pushes and deletions; require linear history (optional)
- [ ] Do not allow bypassing the above (apply to admins too)
- [ ] Repository → Settings → Code security: enable **Secret scanning** and **push protection** where your plan offers them, plus **Dependabot alerts**
- [ ] Actions → General: "Require approval for all outside collaborators"; workflow permissions = **read** by default

## 4. Independent review (second opinion)
The AI that wrote the code is not an independent reviewer. In order of cost:
1. **Fresh-context review (free):** open a **new session** (no authoring history) and run `ai-review`, or Claude Code's built-in `/security-review`. For R2+, a different vendor's model is even more independent: the same prompt, in Codex or Gemini.
2. **Automated advisory review (paid per run):** enable `ai-playbook-ai-review.yml` and label R2+ PRs `ai-review`. It's advisory only. It is not hardened against prompt injection, so it is restricted to same-repo PRs.
3. **Human review (mandatory):** someone who reads every line. A second reviewer for code-owned paths.

## 5. Local early warning (optional)
Catch secrets before they're even committed with the gitleaks pre-commit hook (see the gitleaks README, "Pre-Commit"). It's optional: CI is the real gate, because local hooks can be skipped.

## 6. Switching a gate off
Each gate has a repository variable (`AI_GATE_SECRETS`, `AI_GATE_SAST`, `AI_GATE_DEPENDENCIES`, `AI_GATE_QUALITY`, `AI_GATE_PR_HYGIENE` = `off`). A skipped required check counts as **passed** on GitHub, so `gate / settings` makes every opt-out visible on each PR, and `AI_GATES_LOCKED=true` turns any opt-out into a failure. Prefer suppressing a single finding (`.gitleaks.toml`, `nosemgrep`, `osv-scanner.toml` with `effectiveUntil`) over switching a gate off. Every opt-out needs an ADR. Full list: `{{PB}}/guides/CONFIGURATION.md` §4.

## 7. Rules for the AI
- CI/CD, `.gitleaks.toml`, CODEOWNERS and branch settings are **protected** (AGENTS.md §16). The AI proposes changes; it never weakens a gate, adds an allowlist or skips checks on its own.
- A failing gate is a finding to fix (or to escalate with an ADR), never something to silence.
- Upgrading a pinned action or tool version is a `dependency` task: verify the release, re-pin by SHA, and record an ADR.

## 8. Note on tool longevity
The gitleaks README says the project is "feature complete" and will receive security patches only, with its author moving to Betterleaks. gitleaks remains fine to use. Review the choice at the twice-yearly playbook review, and switch by ADR when a successor has stable releases.

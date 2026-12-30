# AI Usage Policy (template: fill in the `<…>` items, have it approved, then publish)

**Owner:** <CTO name>   **Approved:** <date>   **Review:** every 6 months, or after any AI-related incident
**Applies to:** all employees, contractors and agents using AI tools on company code, data or systems.

> Use this to answer "how do you control AI and your data?" from customers, investors and auditors. Keep it short and true. A policy you don't follow is worse than none.

## 1. Principles
1. **Humans own the outcome.** AI output is a draft. The person who merges it is accountable for it.
2. **Approved tools only,** on **business or enterprise plans** where our data is not used for training.
3. **Data stays classified.** What may be shared with an AI tool depends on its classification (§3).
4. **Guardrails are mandatory:** the AI Engineering Playbook (global install) + the CI gates (`guides/ENFORCEMENT.md`) on every product repo.

## 2. Approved tools and plans
| Tool | Plan / tier | Data-use setting | Approved for data up to | Admin / owner |
|------|-------------|------------------|-------------------------|---------------|
| <e.g. Claude Code / Claude for Work> | <Team / Enterprise> | <training off by contract> | <Confidential> | <name> |
| <e.g. ChatGPT> | <Team / Enterprise> | <training off> | <Internal> | <name> |
| <e.g. GitHub Copilot> | <Business / Enterprise> | <…> | <Confidential> | <name> |
| <…> | | | | |

- **Not approved:** personal/free accounts for company work; browser extensions or plugins not listed; uploading code to unlisted AI websites.
- **New tools** need a request with: vendor terms on data retention and training, SSO support, admin controls, region/hosting, and security docs (e.g. a SOC 2 report). The owner records the decision.
- **Accounts:** company SSO where available; remove access within 24h of offboarding; spend limits per team (see `guides/MODEL_ROUTING.md`).

## 3. Data classification: what may go into an AI tool
| Class | Examples | Allowed in AI tools? |
|-------|----------|----------------------|
| **Public** | Open-source code, public docs | Any approved tool |
| **Internal** | Our source code, architecture, internal docs | Approved tools only |
| **Confidential** | Customer business data, unreleased financials, security findings | Only tools approved for Confidential; minimum necessary |
| **Restricted** | **Secrets** (keys, tokens, passwords, `.env`), **personal data** (PII), payment data, health data, production database dumps | **Never.** Use synthetic or masked data instead |

The playbook already blocks AI reads of `.env*`, keys and credential files (Claude Code deny-list) and forbids secrets or PII in prompts, code, logs and lessons.

## 4. Engineering rules (summary of the playbook; the playbook is authoritative)
- Every product repo runs the **required CI gates** and branch protection: PR + approval + status checks, no direct pushes or force-push to main.
- **R2+ changes** (auth, payments, personal data, schema, infra, dependencies) need a threat model and a second reviewer. R3 (production, irreversible) actions are executed by humans only, via a runbook.
- **No production credentials** or production access for AI agents. No AI-initiated deploys.
- **Dependencies** suggested by AI are verified (they can be hallucinated or typosquatted) and approved via an ADR.
- AI-generated code follows the same licence rules as human code. Don't paste third-party code whose licence we can't accept.

## 5. Incidents
**A secret was exposed** (in code, a prompt, a log or a chat):
1. Rotate or revoke it **immediately**, even if the leak seems small.
2. Remove it from code and history where possible.
3. Check the access logs for misuse.
4. Record it in the incident log within 24h.

Cleanup alone is not remediation; **rotation is**.

**Restricted data was sent to an AI tool:**
1. Stop and notify <security contact> within 24h.
2. Request deletion from the vendor if their terms allow it.
3. Assess whether you have notification obligations (e.g. GDPR or contracts).

**The AI did something unexpected or harmful** (deleted files, ran an unapproved command, followed injected instructions): preserve the session log, report it, and add a lesson (`LEARNINGS.md`) or a playbook proposal.

**Contacts:** security <…> · tool admin <…> · CTO <…>

## 6. Training and acknowledgement
New team members read `TEAM_QUICKSTART.md`, `PLAYBOOK.md` and this policy, and confirm in writing. The yearly refresher covers new tools, incidents and playbook changes.

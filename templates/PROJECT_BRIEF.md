# Project Brief

> The north star for every AI session. Keep it short (1–2 pages) and current.
> The AI reads this first. Anything not covered here, the AI must ask about.

## 1. Product in one sentence
<What it is, for whom, and the problem it solves.>

## 2. Users & key journeys
| User type | Top journeys (in priority order) |
|-----------|----------------------------------|
| e.g. Customer | Browse menu → order → pay → track |
| e.g. Admin | Manage menu, view orders, refunds |

## 3. Goals (this quarter / release)
1. …
2. …

## 4. Non-goals (explicitly NOT doing)
> The most important section against drift. If the AI starts on one of these, it has drifted.
- …
- …

## 5. Constraints
- **Stage:** prototype | beta | GA (sets the launch bar in `{{PB}}/guides/PRODUCTION_BASELINE.md`)
- **Tech stack (fixed):** e.g. React + Vite, Node/Express, PostgreSQL
- **Hosting / runtime:** …
- **Compatibility:** browsers, devices, API consumers
- **Performance budgets:** e.g. p95 API < 300 ms, LCP < 2.5 s
- **Security / compliance:** e.g. PCI scope, GDPR, data residency
- **Auth model:** e.g. JWT in HttpOnly cookie; roles: customer, staff, admin; multi-tenant? (how the tenant is resolved)
- **Data classification:** which data is Restricted (PII, payment, credentials) and where it lives
- **Security tooling available:** e.g. `npm audit`, gitleaks, semgrep, Dependabot (and the commands to run them)
- **Budget / cost limits:** …

## 6. Architecture at a glance
<A short description or diagram link: main modules, data stores, external services, auth model.>

## 7. Conventions
- Folder structure: …
- Naming: …
- Error handling pattern: …
- Testing: framework, where tests live, how to run them
- Commands: `npm run dev`, `npm test`, `npm run lint`, `npm run build`

## 8. Environments
| Env | URL | Notes |
|-----|-----|-------|
| local | http://localhost:… | how to start |
| staging | … | |
| prod | … | **AI must never touch this** |

## 9. Project rules for AI
> Repo-specific rules every AI must follow, on top of the team playbook. Keep this short.
- e.g. Always restart both the API (port 3000) and the web dev server (port 5173) after server changes
- e.g. Never edit files in `client/public/legacy/`
- e.g. Use the `apiClient` wrapper for all HTTP calls

## 10. Contacts / owners
- Product: …
- Tech lead: …

## 11. Playbook settings
> Read by the AI at session start. Defaults are the safe choice; change a value only with a reason. Allowed values and effects: `{{PB}}/guides/CONFIGURATION.md` §3. Items marked ADR need a decision in `DECISIONS.md` with *Risk accepted by* and a review date. Security rules (AGENTS.md §0.8–13) are not settings.

| Setting | Value | ADR (if non-default and required) |
|---|---|---|
| discovery | full | |
| r1_approval | over-threshold | |
| intake_line | on | |
| report | full | |
| checkpoint_commits | ask | |
| adrs | all | |
| lessons | on | |
| resume_packet | every-task | |
| model_advice | on | |
| production_baseline | on | |

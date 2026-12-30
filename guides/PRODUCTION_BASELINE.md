# Production baseline: launch foundations for a whole product

> `PRODUCTION_READINESS.md` checks one **change**. This guide checks the **product**: the foundations that must exist before real users and real data arrive. The AI checks them at `ai-init`, before a first release (`ai-launchcheck`), and whenever a change touches one of them. Each gap becomes an OpenSpec change, or a recorded decision to accept it.
>
> **Honest limit:** no checklist makes a product production grade on its own. This one makes sure nothing is *forgotten*, and that every gap is either fixed or knowingly accepted by a named human.

## How to use it
- **Stage** decides the bar. Set it in `PROJECT_BRIEF.md` §5 (*Constraints*) as `Stage: prototype | beta | GA`.
  - **prototype:** only the ⛔ items marked *always*. Fake or no real user data.
  - **beta:** everything in the **Beta** column. Real users, limited scale.
  - **GA:** everything in **GA**. Paying customers, public launch, or Restricted data.
- **Status per item:** ✅ done (with evidence) · ❌ gap (with risk and the change that fixes it) · ➖ N/A (with reason) · ⚠️ accepted risk (ADR with *Risk accepted by* and review date).
- **Evidence** means a file, a command's output, a screenshot or a link. "We have it" is not evidence (AGENTS.md §0.6).
- ⛔ = launch blocker at that stage.

## 1. Security foundations
| # | Item | Beta | GA | Evidence |
|---|---|---|---|---|
| S1 | ⛔ *always*: no secrets in code or history; secrets from env or a vault; rotation procedure written | ✅ | ✅ | gitleaks clean; where secrets live |
| S2 | ⛔ *always*: authentication + **object-level** authorization on every endpoint; deny by default | ✅ | ✅ | route inventory with the guard on each; IDOR tests |
| S3 | ⛔ Server-side validation (allowlists) on all input; parameterised queries; output encoding | ✅ | ✅ | SAST gate green; tests for invalid input |
| S4 | ⛔ CI gates on and required (secrets, SAST, dependencies, quality); branch protection | ✅ | ✅ + `AI_GATES_LOCKED` | ENFORCEMENT §3 checklist |
| S5 | Security headers (CSP, HSTS, X-Content-Type-Options, frame-ancestors), secure cookies, CORS allowlist | ✅ | ✅ | header scan of the running app |
| S6 | Rate limiting / brute-force protection on auth, OTP, password reset and expensive endpoints | ✅ | ✅ | config + a test that hits the limit |
| S7 | MFA for admin and staff accounts; least-privilege roles; admin actions audited | — | ⛔ | role matrix; audit log sample |
| S8 | No critical/high known vulnerabilities in shipped dependencies (or an ADR per exception) | ✅ | ⛔ | OSV / `npm audit` output |
| S9 | Threat model for the product's main flows (auth, money, PII, uploads, integrations) | ✅ | ✅ | `threat-model.md` per R2 change |
| S10 | Independent security review (fresh-context AI + human); external pentest for Restricted data or enterprise customers | — | ✅ | review report; pentest letter |
| S11 | `/.well-known/security.txt` and a way to report vulnerabilities | — | ✅ | URL |
| S12 | Cloud/IAM: no root keys in use, least-privilege deploy role, MFA on cloud accounts, no public buckets/DBs | ✅ | ⛔ | IAM review notes |

## 2. Data
| # | Item | Beta | GA | Evidence |
|---|---|---|---|---|
| D1 | ⛔ Automated backups of every datastore | ✅ | ✅ | backup config |
| D2 | ⛔ **Restore tested** (a real restore into a scratch environment, timed) | ✅ | ✅ quarterly | restore log with date and duration |
| D3 | RPO / RTO written and met by D1–D2 | — | ✅ | numbers in the brief |
| D4 | Encryption in transit (TLS everywhere) and at rest (DB, disks, backups) | ✅ | ✅ | config |
| D5 | Migrations reversible (expand → migrate → contract); never edit applied migrations | ✅ | ✅ | migration folder review |
| D6 | PII inventory: what is collected, why, where stored, who can see it | ✅ | ✅ | data map |
| D7 | Retention and deletion: user data can be exported and deleted on request | — | ✅ | endpoint or runbook + test |
| D8 | Data integrity: constraints, transactions and idempotency on money/stock/order flows | ✅ | ✅ | schema + tests for double-submit |

## 3. Reliability and performance
| # | Item | Beta | GA | Evidence |
|---|---|---|---|---|
| R1 | Health/readiness endpoints; the platform restarts unhealthy instances | ✅ | ✅ | endpoint + platform config |
| R2 | Timeouts, retries with backoff and circuit breaking on every external call | ✅ | ✅ | code review |
| R3 | SLOs for the top journeys (availability, latency) | — | ✅ | SLO doc |
| R4 | Load test at expected peak × 2 for the top journeys | — | ✅ | load-test report |
| R5 | Performance budgets (API p95, page LCP/INP, bundle size) checked in CI or before release | — | ✅ | budget + measurement |
| R6 | No single point of failure that takes the product down for longer than the RTO; DR plan written | — | ✅ | architecture note |
| R7 | Graceful degradation when a dependency (payments, email, maps) is down | ✅ | ✅ | test or demo |

## 4. Observability
| # | Item | Beta | GA | Evidence |
|---|---|---|---|---|
| O1 | ⛔ Structured logs with request/correlation IDs, **no secrets or PII** | ✅ | ✅ | log sample |
| O2 | ⛔ Error tracking with alerts (unhandled exceptions, frontend errors) | ✅ | ✅ | tool + a test alert |
| O3 | Metrics: traffic, errors, latency, saturation (the four golden signals) | — | ✅ | dashboard link |
| O4 | Alerting on SLO burn / error spikes, routed to a named on-call person | — | ✅ | alert rules + on-call list |
| O5 | Audit log for security-relevant actions (login, role change, refunds, data export, admin actions) | ✅ | ✅ | audit log sample |
| O6 | Uptime check from outside your network | ✅ | ✅ | monitor link |

## 5. Delivery
| # | Item | Beta | GA | Evidence |
|---|---|---|---|---|
| V1 | ⛔ Separate environments (local, staging, prod) with separate credentials and data | ✅ | ✅ | env table in the brief |
| V2 | ⛔ Deploys only from CI, **after** the gates pass; no manual edits on servers | ✅ | ✅ | deploy workflow `needs:` the gates |
| V3 | ⛔ Rollback in minutes, written and tried once | ✅ | ✅ | runbook + rehearsal date |
| V4 | Infrastructure as code, reviewed like code | — | ✅ | IaC folder |
| V5 | Zero-downtime deploys and migrations | — | ✅ | deploy strategy |
| V6 | Feature flags for risky launches, with an owner and a removal date | — | ✅ | flag list |
| V7 | Post-deploy smoke test (automated) | ✅ | ✅ | job or script |

## 6. Product quality
| # | Item | Beta | GA | Evidence |
|---|---|---|---|---|
| Q1 | ⛔ Automated tests for every requirement scenario of the top journeys; tests run in CI | ✅ | ✅ | traceability table |
| Q2 | End-to-end smoke tests for the top 3–5 journeys | ✅ | ✅ | e2e suite |
| Q3 | Every screen has loading, empty, error and success states; errors are human-readable | ✅ | ✅ | review |
| Q4 | Accessibility: WCAG 2.2 AA for the top journeys (keyboard, contrast, labels, focus) | — | ✅ | audit report |
| Q5 | Browser/device support matrix tested | — | ✅ | matrix |
| Q6 | Lint, type checks and formatting enforced in CI | ✅ | ✅ | quality gate |

## 7. Privacy, legal and compliance
| # | Item | Beta | GA | Evidence |
|---|---|---|---|---|
| P1 | Privacy policy and terms published; match what the product actually does (D6) | ✅ | ✅ | URLs |
| P2 | Consent for non-essential cookies/tracking where the law requires it | — | ✅ | banner + config |
| P3 | Applicable law identified (e.g. GDPR, India DPDP Act, CCPA, PCI DSS for card data) and its duties mapped | ✅ | ✅ | compliance note (legal review) |
| P4 | Data processing agreements with processors (hosting, email, analytics, AI vendors); data residency | — | ✅ | DPA list |
| P5 | Card data never touches your servers (use the payment provider's hosted fields/checkout) | ✅ | ✅ | payment flow review |
| P6 | Open-source licences of dependencies compatible with how you ship | — | ✅ | licence report |
| P7 | AI features: no customer data sent to unapproved AI vendors; prompt-injection threat-modelled (`governance/AI_USAGE_POLICY.md`, SECURITY_GUIDE) | ✅ | ✅ | policy + threat model |

## 8. Operations
| # | Item | Beta | GA | Evidence |
|---|---|---|---|---|
| X1 | ⛔ Incident process: who is called, how to communicate, how to roll back | ✅ | ✅ | runbook |
| X2 | Runbooks for the top failure modes (DB down, payments down, leaked secret, bad deploy) | — | ✅ | runbook folder |
| X3 | Blameless post-mortem after every incident; actions tracked | ✅ | ✅ | template + last one |
| X4 | Status page or customer communication channel | — | ✅ | URL |
| X5 | Support path for users (contact, SLA) | ✅ | ✅ | link |
| X6 | Access reviews: leavers removed; shared accounts eliminated | — | ✅ quarterly | review log |

## 9. Cost
| # | Item | Beta | GA | Evidence |
|---|---|---|---|---|
| C1 | Budgets and billing alerts on every cloud and AI account | ✅ | ✅ | alert config |
| C2 | Cost per key unit known (per order, per active user) and reviewed monthly | — | ✅ | dashboard |
| C3 | No unbounded spend paths (auto-scaling caps, API quotas, AI token limits) | ✅ | ✅ | config |

## 10. Documentation
| # | Item | Beta | GA | Evidence |
|---|---|---|---|---|
| W1 | README: what it is, how to run, test and deploy | ✅ | ✅ | file |
| W2 | Architecture overview (one page + diagram) and the ADR log | ✅ | ✅ | `docs/ai/DECISIONS.md` |
| W3 | API contract (OpenAPI or equivalent) for public/partner APIs | — | ✅ | spec file |
| W4 | `openspec/specs/` describes current behaviour of every capability | — | ✅ | specs folder |

## What the AI does with this
1. **At `ai-init`:** asks the stage, records it in the brief, and lists the ⛔ gaps for that stage in the PROGRESS parking lot.
2. **During changes:** when a change touches an area (e.g. adds an upload, a payment, a new datastore), it applies the matching rows to the change's design and tasks.
3. **`ai-launchcheck`:** walks every row for the stage with evidence, gives a verdict, and turns each ❌ into a proposed OpenSpec change (`add-…`, `fix-…`) in priority order.
4. **Never** marks a row ✅ without evidence, and never turns a ⛔ into ⚠️ without a human's ADR.
5. If `production_baseline` is `off` in *Playbook settings* (prototypes, spikes), it skips this guide but still applies the *always* rows (S1, S2).

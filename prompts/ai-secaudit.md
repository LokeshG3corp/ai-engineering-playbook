---
description: Security audit of a module, feature or the whole repo. Findings with severity, evidence and fixes. Read-only
argument-hint: [path or feature; blank = whole repo, prioritised]
---
Run a security audit of: $ARGUMENTS
(If that is empty, audit the whole repository, prioritising auth, data access, input handling, file handling, payments, admin features and configuration.)

Load `{{PB}}/guides/SECURITY_GUIDE.md` and `{{PB}}/checklists/SECURITY_REVIEW.md`. Don't modify code. Never run anything against production or third-party systems.

1. **Attack surface:** entry points, the auth model, data stores, external calls, file handling, secrets and config, CI/CD, containers/IaC.
2. **Tools** (read-only, local, whichever exist): secret scan, SAST, dependency audit, IaC/container scan. Suggest missing tools; don't install them.
3. **Manual review** of what scanners miss: IDOR, tenant isolation, mass assignment, business-logic abuse, race conditions, SSRF, insecure defaults. Also check `openspec/specs/` for missing abuse scenarios.
4. **Findings**, most severe first:
   | Severity | Title | Location | Impact | Evidence (safe) | Fix | Test to add |
5. Also report: quick wins, systemic issues, missing controls.
6. Critical/high findings → the top of the Parking lot (🔴). Accepted risks → ADRs. Recurring patterns → lessons. Never put exploit details anywhere public.

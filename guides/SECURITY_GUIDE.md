# Security Guide (AI reference)

> Load this for every R2+ task, every `security` task, and any change that touches untrusted input, auth, files, URLs, external services or LLM features.
> It is aligned with: OWASP Top 10 (2021 and 2025), OWASP API Security Top 10 (2023), OWASP Top 10 for LLM Applications (2025), OWASP ASVS, NIST SSDF (SP 800-218), NIST SP 800-63B and CWE Top 25.
> **Rule zero:** if you are unsure whether something is safe, treat it as unsafe and ask.

---

## Contents
1. Secure SDLC: what to do at each stage
2. Threat modelling (STRIDE + abuse cases)
3. Access control
4. Authentication, sessions and tokens
5. Input handling and injection
6. Output, browser and frontend security
7. Server-side request forgery (SSRF) and outbound calls
8. Files, uploads and paths
9. Cryptography and secrets
10. Data protection and privacy
11. Business logic and abuse
12. Logging, monitoring and error handling
13. Supply chain, CI/CD, containers and cloud
14. LLM / AI feature security
15. Security testing and tooling
16. Severity and vulnerability handling
17. Secure defaults cheat-sheet

---

## 1. Secure SDLC: what to do at each stage

| Stage | Do |
|-------|----|
| **Intake** | Flag the R2 triggers. Identify data classification and trust boundaries. |
| **Design** | Threat model (§2). Choose secure defaults. Write security ACs (e.g. "user B gets 404 on user A's order"). |
| **Implement** | Follow §3–§14. Use framework security features; never hand-roll them. |
| **Verify** | Security tests (§15), negative/abuse tests, scanners. |
| **Review** | `checklists/SECURITY_REVIEW.md`; a second human reviews R2+ code. |
| **Release** | Secrets present per environment, headers configured, monitoring and alerts on, rollback ready. |
| **Operate** | Patch dependencies, rotate secrets, review logs and alerts, follow the incident process. |

---

## 2. Threat modelling (required for R2+; use `templates/THREAT_MODEL.md`)

Keep it short (15 minutes, not 15 pages), but real.

1. **What are we building?** Components, data flows, **trust boundaries** (browser↔API, API↔DB, service↔third party, tenant↔tenant, user↔admin).
2. **What are we protecting?** Assets: credentials, PII, payment data, business-critical records, availability, reputation.
3. **Who attacks it?** Anonymous internet user, authenticated user, malicious tenant, compromised dependency, insider, compromised AI agent/prompt.
4. **What can go wrong?** Use STRIDE at each trust boundary:

| Threat | Question | Typical mitigation |
|--------|----------|--------------------|
| **S**poofing | Can someone pretend to be another user or service? | Strong authn, MFA, mTLS/signed requests between services |
| **T**ampering | Can data be modified in transit, at rest or in the client? | TLS, integrity checks/signatures, server-side recomputation (never trust client prices) |
| **R**epudiation | Can someone deny an action? | Audit logs with actor, time, action, target; tamper-resistant storage |
| **I**nformation disclosure | Can data leak? | Object-level authz, field filtering, encryption, generic errors, no PII in logs |
| **D**enial of service | Can it be overwhelmed? | Rate limits, pagination, payload/time limits, timeouts, queueing |
| **E**levation of privilege | Can a user gain rights they shouldn't have? | Server-side role checks, no mass assignment of `role`/`isAdmin`, least privilege |

5. **Abuse cases.** For each feature, write at least 3 sentences of the form "As an attacker, I…". For example: *"As an attacker, I change `orderId` in the URL to view others' orders"*, *"…replay the coupon request 50 times in parallel"*, *"…upload `shell.php` renamed to `.jpg`"*.
6. **Mitigations → tests.** Every mitigation becomes an AC with a test.

---

## 3. Access control (the #1 web risk)

- **Deny by default.** New routes require authentication unless they are explicitly marked public.
- **Enforce on the server** in a central middleware/policy layer, never only in the UI.
- **Object-level authorization (BOLA/IDOR).** For every resource read or written by ID, check that *this* user may access *this* object. Scope queries: `WHERE id = ? AND owner_id = ?`.
- **Function-level authorization (BFLA).** Admin and privileged endpoints check the role on the server, and are not just hidden in the UI.
- **Property-level authorization (BOPLA / mass assignment).** Allowlist the fields that may be written (`role`, `isAdmin`, `price`, `ownerId`, `tenantId`, `status` must never be settable from the request body). Allowlist the fields that are returned, and never serialise whole DB rows.
- **Multi-tenancy.** Take the tenant ID from the authenticated session, **never** from the request. Enforce it in every query (or with DB row-level security). Write cross-tenant tests.
- **Use non-enumerable IDs** (UUID/ULID) for public resources. Authorization is still required.
- Return **404 rather than 403** where revealing that something exists is a risk.
- **Test it.** For each protected endpoint, test: anonymous → 401; other user → 403/404; owner → 200; lower role on an admin route → 403.

---

## 4. Authentication, sessions and tokens

- **Use the framework's or a proven provider's auth.** Never write your own password storage, session or token logic.
- **Passwords** (NIST SP 800-63B):
  - minimum 8 characters, ideally 12 or more; allow at least 64 and allow all characters
  - check against breached-password lists
  - no forced composition rules or periodic rotation
- **Hashing:** **Argon2id** (preferred), scrypt, or **bcrypt** with cost ≥ 10. Never MD5, SHA-1 or plain SHA-256 for passwords.
- **Login:**
  - generic errors ("invalid email or password") so accounts can't be enumerated
  - rate limiting and progressive delays per account and per IP
  - MFA available, and required for admins
- **Sessions:** regenerate the session ID on login and on privilege change; invalidate it on logout and password change; set idle and absolute timeouts.
- **Cookies:** `Secure; HttpOnly; SameSite=Lax` (or `Strict`); the `__Host-` prefix where possible.
- **JWT:**
  - pin the algorithm (reject `none` and algorithm switching)
  - verify the signature; validate `exp`, `nbf`, `iss` and `aud`
  - short-lived access tokens (≤ 15 minutes); rotating refresh tokens with reuse detection
  - in browsers, keep tokens in HttpOnly cookies, not `localStorage`
- **Password reset and email verification tokens:** random (CSPRNG), single-use, short-lived (≤ 1 hour), stored **hashed**, invalidated after use. The response must not reveal whether the email exists.
- **OAuth/OIDC:** Authorization Code + PKCE; validate `state` and `nonce`; exact redirect-URI matching.
- **CSRF:** with cookie auth, rely on SameSite cookies plus CSRF tokens (or framework protection) for state-changing requests. Never change state with GET.
- **Service-to-service:** use short-lived credentials (OIDC/workload identity) instead of long-lived keys.

---

## 5. Input handling and injection

- **Validate at the boundary with a schema** (zod, joi, pydantic, class-validator, …): type, length, format, range, enum. Use **allowlists**, not blocklists.
- **SQL/NoSQL:** use parameterised queries or the ORM's query builder. Never concatenate user input into queries. Watch for raw-query escape hatches and operator injection (`{"$gt": ""}` in MongoDB).
- **OS commands:** avoid shelling out. If you must, use argument arrays (`execFile`/`spawn` without `shell: true`) and allowlist the values.
- **Code evaluation:** no `eval`, `new Function`, `exec` or dynamic `require`/`import` of user input.
- **Deserialization:** never deserialize untrusted data with native object serializers (pickle, Java serialization, YAML full loaders). Use JSON plus schema validation.
- **Template injection:** never build templates from user input. Pass it in as variables.
- **XML:** disable external entities and DTDs (XXE).
- **Prototype pollution (JS):** don't deep-merge untrusted objects into plain objects. Reject `__proto__`, `constructor` and `prototype` keys.
- **ReDoS:** avoid catastrophic regexes on user input; bound the input length.
- **Header/log injection:** strip CR/LF from values placed in headers or logs.
- **LDAP/XPath/GraphQL:** parameterise. For GraphQL, limit query depth and complexity and disable introspection in production if it isn't needed.

---

## 6. Output, browser and frontend security

- **XSS:**
  - rely on framework auto-escaping (React, Vue, Angular templates)
  - avoid `dangerouslySetInnerHTML`, `v-html`, `innerHTML`, `document.write`
  - if HTML is required, sanitise it with a vetted library (e.g. DOMPurify) using a strict allowlist
- **URLs from users:** allow only `http:`/`https:` schemes (block `javascript:` and `data:`); add `rel="noopener noreferrer"` to external links.
- **Security headers:**
  - `Content-Security-Policy`: no `unsafe-inline`/`unsafe-eval`; use nonces or hashes; set `frame-ancestors`
  - `Strict-Transport-Security`
  - `X-Content-Type-Options: nosniff`
  - `Referrer-Policy: strict-origin-when-cross-origin`
  - `Permissions-Policy`
- **CORS:** an explicit origin allowlist. Never `*` together with credentials, and never reflect the `Origin` header blindly.
- **Clickjacking:** CSP `frame-ancestors 'none'` (or a specific allowlist).
- **Client storage:** no secrets, tokens or PII in `localStorage`, `sessionStorage` or URLs. The client bundle is **public**: no API secrets in frontend env vars.
- **Third-party scripts:** keep them to a minimum; use Subresource Integrity (SRI) for CDN assets.
- **Open redirects:** redirect only to relative paths or an allowlist of hosts.

---

## 7. Server-side request forgery (SSRF) and outbound calls

- Avoid fetching user-supplied URLs. If it's required:
  - allowlist schemes (`https`) and hosts/domains
  - resolve DNS and **block private, loopback, link-local and metadata ranges** (`10/8`, `172.16/12`, `192.168/16`, `127/8`, `169.254/16` including `169.254.169.254`, `::1`, `fc00::/7`), and re-check after redirects
  - disable redirects or re-validate each hop
  - set timeouts and response-size limits
  - route through an egress proxy where available
- **Third-party APIs:** treat responses as untrusted input (validate them). Set timeouts, handle failures, keep credentials scoped, and verify webhook signatures and timestamps (replay protection).

---

## 8. Files, uploads and paths

- **Uploads:**
  - allowlist extensions **and** verify content type by magic bytes
  - enforce size limits (request and per file) and limit archive depth/ratio (zip bombs)
  - store under random names in object storage or outside the web root, never executable
  - serve with `Content-Disposition: attachment` and the correct `Content-Type`
  - re-encode images and strip metadata; malware-scan where required
- **Path traversal:** never build file paths from user input. If it's unavoidable, normalise, resolve and check that the result stays inside the base directory. Reject `..`, absolute paths and null bytes.
- **Downloads:** apply object-level authz to every file. Use signed, short-lived URLs for object storage.

---

## 9. Cryptography and secrets

- **Algorithms:**
  - symmetric: AES-256-GCM or ChaCha20-Poly1305
  - hashing (non-password): SHA-256 or better; HMAC-SHA-256 for integrity
  - signatures: Ed25519 / ECDSA P-256 / RSA-PSS (≥ 3072)
  - never: MD5, SHA-1, DES/3DES, RC4 or ECB mode for security purposes
- **Randomness:** a CSPRNG only (`crypto.randomBytes`/`randomUUID`, `secrets` in Python). Never `Math.random()` for tokens or IDs.
- **TLS:** 1.2+ everywhere, including internal traffic where possible. **Never disable certificate verification** (`rejectUnauthorized: false`, `verify=False`), not even "just for local".
- **Keys:** keep them in a KMS or secret manager; rotate them; separate them per environment; never reuse a key across purposes.
- **Secrets handling:**
  - load from env or a secret manager; fail closed if a required secret is missing
  - never put them in code, git, logs, error messages, URLs, client bundles, Docker images/layers, CI logs or AI prompts
  - `.env` is in `.gitignore`; `.env.example` holds names only, no values
  - if a secret is committed: **treat it as compromised, rotate it immediately**, then clean the history. Deleting the file is not enough.
- Use constant-time comparison for secrets, tokens and signatures.

---

## 10. Data protection and privacy

**Classify the data you touch:**

| Class | Examples | Handling |
|-------|----------|----------|
| Public | Marketing content, public menu | No restrictions |
| Internal | Internal configs, non-sensitive metrics | Authenticated access |
| Confidential | Business data, order history | Authz + encryption in transit + audit on bulk access |
| **Restricted** | Passwords, tokens, payment data, government IDs, health data, precise location | Encryption at rest + in transit, strict access, never logged, minimised, retention limits; PCI/HIPAA/GDPR rules may apply |

- **Data minimisation:** collect, store and return only what is needed.
- **Payment card data:** never store PAN/CVV. Use the processor's tokenisation and hosted fields to stay out of PCI scope.
- **Retention and deletion:** define how long data is kept, and make sure deletion and export (GDPR/CCPA) still work after your change.
- **Non-production environments:** no real PII in dev, test or fixtures. Use synthetic data.
- **Analytics and third parties:** don't send PII without a legal basis and approval.

---

## 11. Business logic and abuse

- **Never trust client-computed values:** price, totals, discounts, quantities, roles, status transitions. Recompute them on the server.
- **Race conditions:** coupons, balances, inventory and votes need atomic operations, row locks or unique constraints. Test with parallel requests.
- **Workflow integrity:** enforce state machines on the server (you can't ship an unpaid order or skip steps).
- **Limits:** negative, zero and huge quantities; quotas per user; rate limits on sensitive flows (signup, OTP, password reset, checkout, search, export).
- **Idempotency:** payments, webhooks and retries use idempotency keys.
- **Bots and automation:** consider CAPTCHA or proof-of-work on abusable public flows, and use it sparingly.

---

## 12. Logging, monitoring and error handling

- **Log security events:**
  - login success and failure, logout, MFA changes
  - password and email changes, role or permission changes
  - authz failures, admin actions, data exports, rate-limit hits, validation failures at scale
- **Each log entry includes:** timestamp (UTC), actor/user ID, tenant, action, target, result, request/correlation ID, source IP.
- **Never log:** passwords, tokens, session IDs, API keys, full card numbers, secrets, or full PII payloads. Mask or redact them.
- **Errors:** users see a generic message plus a reference ID; the logs get the details. No stack traces, SQL or internal paths in responses.
- **Fail securely:** an error during an authz check means **deny**, never allow.
- **Alerts** on spikes in auth failures, 5xx errors, authz denials and unusual data exports.
- Audit logs for sensitive actions are append-only and kept per policy.

---

## 13. Supply chain, CI/CD, containers and cloud

**Dependencies**
- Commit lockfiles. Pin versions. Install reproducibly (`npm ci`, `pip install --require-hashes` where used).
- Verify every new package (AGENTS.md §11.3): it exists, it's reputable, it isn't a typosquat or a hallucinated name, it's maintained, its licence is OK, and it has no critical CVEs.
- Prefer fewer dependencies. A 10-line utility doesn't need a package.
- Run software composition analysis (SCA) in CI (`npm audit`, `pip-audit`, `osv-scanner`, Dependabot/Renovate). Fail on high/critical issues that have a fix.
- Be careful with `postinstall` scripts and with packages that execute code on install.
- Generate an SBOM for released artefacts where required.

**CI/CD**
- Least-privilege tokens (in GitHub Actions: `permissions: contents: read` by default).
- Pin third-party actions to a full commit SHA.
- Never expose secrets to untrusted PRs from forks. Be very careful with `pull_request_target` and `workflow_run`.
- Never interpolate untrusted input (PR titles, branch names) directly into `run:` scripts (script injection). Pass it through env vars.
- Use OIDC federation for cloud deploys instead of long-lived cloud keys.
- Protected branches, required reviews and status checks; signed releases or provenance where possible.

**Containers**
- Minimal, pinned base images (by digest); run as non-root; read-only filesystem where possible; drop capabilities.
- No secrets in images, layers or build args. Use runtime secrets.
- Scan images (e.g. `trivy image`).

**Cloud / IaC**
- No public storage buckets unless they are intentionally public and documented.
- Least-privilege IAM (no `*:*`); separate roles per service.
- No `0.0.0.0/0` on admin ports (SSH/RDP/DB).
- Encryption at rest on; audit logging (e.g. CloudTrail) on.
- Scan IaC (e.g. `trivy config`, `checkov`) and review `plan` output before applying.

---

## 14. LLM / AI feature security (when the product itself uses an LLM)

Aligned with the OWASP Top 10 for LLM Applications (2025):

| Risk | Required controls |
|------|-------------------|
| **Prompt injection** (direct and indirect, via documents, web pages, emails, tool results) | Treat all model input and retrieved content as untrusted; separate system instructions from user content; never let model output alone authorise actions; human confirmation for sensitive actions |
| **Sensitive information disclosure** | Don't put secrets or other users' data in prompts or context; filter outputs; apply per-user authz to retrieved documents (RAG) **before** they reach the model |
| **Supply chain** (models, datasets, plugins) | Use trusted model sources; pin versions; review plugins/tools |
| **Data and model poisoning** | Validate the provenance of training/fine-tune/RAG data; restrict who can write to knowledge bases |
| **Improper output handling** | Model output is untrusted input: encode it before rendering (XSS), never pass it to SQL/shell/`eval`, validate structured output against a schema |
| **Excessive agency** | Least-privilege tools; read-only by default; scoped credentials; allowlisted actions; rate limits; human-in-the-loop for writes, payments, emails, deletes |
| **System prompt leakage** | No secrets or authz logic in system prompts. Assume the system prompt will be extracted. |
| **Vector/embedding weaknesses** | Tenant isolation in vector stores; access control on embeddings; sanitise ingested content |
| **Misinformation** | Ground answers in sources, show citations, communicate uncertainty, keep humans in the loop for consequential output |
| **Unbounded consumption** | Token/request quotas per user, max input size, timeouts, cost alerts |

---

## 15. Security testing and tooling

Use the tools the project already has. If something critical is missing, **suggest** adding it; don't install it without approval.

| Type | Purpose | Examples |
|------|---------|----------|
| Secret scanning | Find committed secrets | `gitleaks detect`, GitHub secret scanning, pre-commit hook |
| SAST | Insecure code patterns | `semgrep --config auto`, CodeQL, ESLint security plugins, Bandit (Python) |
| SCA | Vulnerable dependencies | `npm audit --audit-level=high`, `pip-audit`, `osv-scanner`, Dependabot |
| Container/IaC | Image and config issues | `trivy image <img>`, `trivy fs .`, `trivy config .`, `checkov` |
| DAST | Running-app issues | OWASP ZAP baseline scan against **local/staging only** |
| Security unit/integration tests | Prove the mitigations | See below |

**Security tests you must write for R2+ changes:**
- Authn: no token or an invalid/expired token → 401.
- Authz: another user's resource → 403/404; lower role on a privileged action → 403; cross-tenant access → denied.
- Validation: oversized, malformed and wrong-type input → 400, with no 500 and no stack trace.
- Injection: payloads like `' OR 1=1 --` and `<script>alert(1)</script>` are handled safely (stored and rendered inertly).
- Mass assignment: sending `role=admin` or `price=0` has no effect.
- Rate limiting: the N+1th request → 429 (where a limit is defined).
- Business logic: parallel requests can't double-spend; you can't skip states.

**Never** run scanners, fuzzers or exploit attempts against production or third-party systems.

---

## 16. Severity and vulnerability handling

| Severity | Examples | Action |
|----------|----------|--------|
| **Critical** | RCE, auth bypass, SQL injection on sensitive data, exposed production secrets, cross-tenant data access | Stop work, report immediately, recommend rotating or containing; release blocker |
| **High** | Stored XSS, IDOR on PII, SSRF to internal network, privilege escalation, missing authz on write | Report immediately; release blocker |
| **Medium** | Reflected XSS with constraints, CSRF on low-impact actions, missing rate limits on auth, verbose errors | Fix in this or the next iteration; ticket it |
| **Low** | Missing minor headers, information leaks with low impact | Ticket it |

**Finding format:** `Severity | Title | Location (file:line) | Impact (who can do what) | Evidence/repro (minimal, safe) | Fix | Test`.
Follow the repo's `SECURITY.md` or responsible-disclosure process. Don't discuss vulnerabilities in public issues or PRs.

---

## 17. Secure defaults cheat-sheet

```
Authn required by default        Authz checked per object        Tenant from session, not request
Validate with schema + allowlist Parameterised queries only      No eval / shell / unsafe deserialize
Escape output; sanitise HTML     CSP + HSTS + nosniff + CORS allowlist
HttpOnly Secure SameSite cookies Short-lived tokens, rotate refresh  Argon2id/bcrypt for passwords
CSPRNG for tokens                TLS verify always ON            Secrets from env/secret manager only
Timeouts on all outbound calls   SSRF allowlist + block private IPs  Uploads: type+size+random name
Rate-limit auth & costly flows   Idempotency for money/webhooks  Recompute prices server-side
Log security events, never secrets  Generic errors to users      Fail closed
Pin deps + lockfile + scan       Least-privilege CI/IAM/containers   No PII in non-prod
```

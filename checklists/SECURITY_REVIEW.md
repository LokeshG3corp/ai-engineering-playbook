# Security Review Checklist

> Required for every R2+ change and every `security`/`review` task. ⛔ = release blocker.
> Mark each item ✅ pass (with evidence), ❌ fail, or ➖ N/A (with a reason). Details are in `guides/SECURITY_GUIDE.md`.

## Design
- [ ] ⛔ Threat model done for R2+ (assets, trust boundaries, STRIDE, abuse cases), with mitigations mapped to tests
- [ ] Data classified; restricted data handled per SECURITY_GUIDE §10

## Access control
- [ ] ⛔ Every new or changed entry point requires authentication (or is explicitly and intentionally public)
- [ ] ⛔ Object-level authorization on every resource accessed by ID (no IDOR/BOLA)
- [ ] ⛔ Function-level authorization on privileged actions, enforced on the server
- [ ] ⛔ No mass assignment: writable fields allowlisted; `role`, `price`, `ownerId`, `tenantId` and `status` not client-settable
- [ ] ⛔ Tenant isolation: tenant comes from the session; cross-tenant tests exist
- [ ] Responses return only allowlisted fields (no whole-row serialisation)

## Authentication & sessions
- [ ] Framework or provider auth used; no custom crypto or session logic
- [ ] Passwords hashed with Argon2id/bcrypt/scrypt
- [ ] Session/token: HttpOnly + Secure + SameSite, rotation on login, expiry, revocation
- [ ] JWT: algorithm pinned; `exp`/`iss`/`aud` validated
- [ ] Generic auth errors (no account enumeration); rate limiting on login, OTP and reset
- [ ] CSRF protection on state-changing cookie-authenticated requests

## Input & injection
- [ ] ⛔ Server-side schema validation on all untrusted input (body, query, params, headers, files, webhooks, third-party responses)
- [ ] ⛔ Parameterised queries only; no string-built SQL, NoSQL or shell
- [ ] No `eval`, dynamic code execution, unsafe deserialization or template injection
- [ ] XML external entities disabled; regexes on user input safe from ReDoS; no prototype-pollution merges

## Output & browser
- [ ] ⛔ No unsanitised HTML rendering (`innerHTML`, `dangerouslySetInnerHTML`, `v-html`) of untrusted content
- [ ] User-supplied URLs restricted to http/https; no open redirects
- [ ] Security headers present (CSP, HSTS, nosniff, frame-ancestors, Referrer-Policy)
- [ ] CORS uses an explicit allowlist; never `*` with credentials
- [ ] No secrets or tokens in client bundles, `localStorage` or URLs

## Outbound, files & paths
- [ ] User-supplied URLs fetched via allowlist; private/metadata IPs blocked (SSRF)
- [ ] Timeouts and size limits on outbound calls; webhook signatures verified
- [ ] Uploads: type allowlist + magic bytes, size limit, random name, non-executable storage
- [ ] ⛔ No path traversal: file paths not built from user input (or resolved and confined)

## Crypto & secrets
- [ ] ⛔ No secrets in code, config committed to git, logs, errors, images or CI output
- [ ] ⛔ TLS certificate verification not disabled anywhere
- [ ] Modern algorithms only; CSPRNG for tokens; constant-time comparisons for secrets
- [ ] New env vars documented in `.env.example` (names only)

## Business logic
- [ ] ⛔ Prices, totals, roles and state transitions computed or enforced on the server
- [ ] Race conditions handled (atomic ops, locks, unique constraints) for money, inventory and coupons
- [ ] Idempotency on payments, webhooks and retried writes
- [ ] Rate limits/quotas on sensitive or expensive flows

## Logging & errors
- [ ] ⛔ No passwords, tokens, secrets or full PII in logs
- [ ] Security events logged (auth, authz failures, admin actions, exports)
- [ ] Users see generic errors; no stack traces or SQL in responses; authz errors fail closed

## Supply chain & pipeline
- [ ] New dependencies verified (exist, reputable, not typosquatted, maintained, licence OK, no critical CVEs) and approved
- [ ] Lockfile committed; dependency scan shows no new high/critical issues with available fixes
- [ ] CI changes: least-privilege tokens, actions pinned to SHA, no untrusted input in `run:`, no secrets for fork PRs
- [ ] Containers: non-root, pinned base, no secrets in layers. IaC: no public buckets, no `0.0.0.0/0` admin ports, least-privilege IAM

## LLM features (if applicable)
- [ ] Retrieved/user content treated as untrusted; model output encoded/validated before use
- [ ] Tools least-privilege; human confirmation for consequential actions; per-user authz on RAG sources
- [ ] No secrets in system prompts; token/cost quotas per user

## Verification
- [ ] ⛔ Security tests exist for authn, authz (other user/tenant/role), validation and abuse cases
- [ ] Scanners run where available (secrets, SAST, SCA), with results attached

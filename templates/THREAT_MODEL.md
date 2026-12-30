# Threat Model: <feature / change>

- **Change:** <openspec/changes/<change-id>>   **Risk tier:** R2 | R3   **Date:** YYYY-MM-DD   **Reviewed by (human):** …

## 1. What are we building?
<2–4 sentences. Components and data flow.>

```
[Browser] --HTTPS--> [API] --SQL--> [DB]
                       └--HTTPS--> [Payment provider]
Trust boundaries: Browser|API, API|DB, API|3rd party, Tenant|Tenant, User|Admin
```

## 2. Assets
| Asset | Classification | Why it matters |
|-------|----------------|----------------|
| e.g. customer orders | Confidential | privacy, business data |
| e.g. session tokens | Restricted | account takeover |

## 3. Actors
- Anonymous internet user · Authenticated customer · Malicious tenant/user · Admin · Compromised dependency · Automated bots

## 4. Entry points
| Entry point | Auth | Input |
|-------------|------|-------|
| `POST /api/orders/:id/cancel` | customer session | path id, body |

## 5. Threats (STRIDE per trust boundary)
| # | STRIDE | Threat | Likelihood (L/M/H) | Impact (L/M/H) | Mitigation | Test |
|---|--------|--------|--------------------|----------------|------------|------|
| 1 | E/I | User cancels another user's order by changing `:id` | H | H | Ownership check in query | `cancel returns 404 for other user` |
| 2 | T | Client sends `refundAmount` in body | M | H | Ignore client amount; compute on server | `ignores refundAmount from client` |
| 3 | D | Cancel endpoint spammed | M | M | Rate limit 10/min/user | `returns 429 after limit` |

## 6. Abuse cases
- As an attacker, I …
- As an attacker, I …
- As an attacker, I …

## 7. Residual risk & decisions
- Accepted risk: … (accepted by: <human>)
- Follow-ups: …

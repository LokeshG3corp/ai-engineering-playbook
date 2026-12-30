# Discovery Interview Guide (AI reference)

> **Goal:** turn a loose prompt ("add order cancellation") into an agreed, testable plan **before any code is written**, by asking the human sharp, well-chosen questions and drilling until the plan is solid.
> Applies to every R1+ `feature`/`change`, whether it arrives as a command or as a normal prompt.

---

## 1. Principles
- **Investigate before asking.** Read the code, existing specs, ADRs, learnings and the brief. Asking what the repo already answers wastes the human's time.
- **Ask the highest-value question first:** rank by impact × uncertainty.
- **Make answering easy:** offer options with one **Recommended** and a one-line reason. The human can reply `1B 2A` or "go with your recommendations".
- **At most 5 questions per round.** Batch them, number them, and never drip-feed.
- **Record everything** in the proposal's Clarifications section, so a different model or teammate never re-asks.
- **Don't guess on critical categories.** Mark `[NEEDS CLARIFICATION]` rather than inventing an answer.

---

## 2. Coverage categories (score each: Clear / Partial / Missing)

| # | Category | Example questions | Critical? |
|---|----------|-------------------|-----------|
| 1 | **Goal and success** | What problem, for whom? How do we measure success? | ✅ |
| 2 | **Users, roles and permissions** | Who can do this? Who must not? Admin overrides? | ✅ |
| 3 | **Scope** | What's explicitly out? MVP versus later (P1/P2/P3)? | ✅ |
| 4 | **Behaviour and flows** | Main flow step by step? Alternative flows? State changes? | ✅ |
| 5 | **Data and domain** | New or changed data? Retention? Ownership? Uniqueness? | |
| 6 | **Errors and edge cases** | Time limits, empty or huge inputs, concurrency, partial failure? | ✅ |
| 7 | **Security and privacy** | Data classification? Abuse scenarios? Audit needs? Compliance? | ✅ |
| 8 | **Non-functional** | Latency, volume, availability, accessibility, i18n, devices? | |
| 9 | **Integrations** | External services, webhooks, other teams' APIs, failure behaviour? | |
| 10 | **UX and copy** | Where in the UI? Loading/empty/error states? Notifications and wording? | |
| 11 | **Constraints** | Deadline, stack limits, backward compatibility, budget? | |
| 12 | **Rollout** | Feature flag? Migration of existing data? Rollback? | |
| 13 | **Acceptance** | What would a reviewer check to say "done"? | ✅ |
| 14 | **Terminology** | Are we using the domain terms consistently? | |

---

## 3. The interview loop

```
Investigate → score coverage → Round 1 (≤5 Qs) → record + update draft → re-score
    → Round 2 … → exit criteria met → PLAN PLAYBACK → approval → write/finish artifacts → build
```

**Exit criteria:**
- No **Missing** category marked ✅ critical.
- Every remaining **Partial** item is written down as an explicit assumption.
- For R2, the human has seen the abuse-case questions (category 7).
- Round limits: R1 ≈ 1 round (0 if everything is clear); R2 ≈ up to 3 rounds. After the limit, present what's left as *"Assumptions I'll proceed with unless you object"*.

**Stop early** if the human says "proceed" or "use your recommendations". Record the defaults you applied as assumptions.

---

## 4. Question format

```
Before I plan this, a few decisions (reply e.g. "1A 2B 3 rec 4: managers only"):

1. Who can cancel an order?                                           [Users & permissions]
   A) Only the customer who placed it   ← Recommended: least privilege, matches current ownership model
   B) The customer or any staff member
   C) The customer, staff and admins (with audit log)

2. Cancellation window?                                               [Behaviour]
   A) 5 minutes after placing   ← Recommended: matches kitchen prep start (orders.js:88)
   B) Until the kitchen accepts the order
   C) Other: ____

3. What if payment was already captured?                              [Errors / Integrations]
   A) Auto-refund through the payment provider   ← Recommended
   B) Mark "refund pending" for staff
   C) Out of scope for now (P2)
```
- Cite evidence from the code when recommending (`orders.js:88`).
- Use short-answer questions (≤ 5-word answers) only when options don't fit.
- Never ask more than one thing per question.

---

## 5. Plan playback (always, before building)

```
Here's the plan. Approve, or tell me what to change:

Goal: Customers can cancel their own order within 5 min; refunds are automatic.
Stories: P1 cancel within window (MVP) · P2 auto-refund · P3 notify kitchen
Requirements: 6 (ORD-3…ORD-8) incl. 2 abuse scenarios · Out of scope: admin cancellations, partial cancels
Risk: R2 (payments) → design + threat model next · Areas: server/routes/orders.js, services/payment.js, OrderStatus.jsx
Assumptions: refunds use the existing provider client; notifications reuse emailService
Verification: integration tests per scenario + manual check in the running app (L4)
Change: openspec/changes/add-order-cancellation/
```

- **Approved** → continue the SDD phases.
- **Changed** → update the artifacts, then play the plan back again.
- **Silence or ambiguity** → don't build.

---

## 6. Anti-patterns
| ❌ | ✅ |
|----|----|
| 15 questions at once | ≤ 5, highest value first |
| Open questions ("what do you want?") | Options with a recommendation |
| Asking what the code shows | Investigate first; cite file:line |
| Starting to code "while they answer" | Playback approval first |
| Answers only in chat | Clarifications section in proposal.md (any model can resume) |

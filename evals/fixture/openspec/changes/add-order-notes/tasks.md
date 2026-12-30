# Tasks: add-order-notes
- [x] T1 Add `note` field to the order model [ORD-NOTE-1]. Verified L2: npm test
- [ ] T2 Add `PATCH /orders/:id/note` with owner check and length validation [ORD-NOTE-1, ORD-NOTE-2]
- [ ] T3 Tests for owner check, 200-char limit, other customer's order → 404 [ORD-NOTE-2]

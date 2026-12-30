# Model Routing: right model, right task, right cost

> Use the strongest model where mistakes are expensive (R2+ design and security). Use cheaper, faster models where they're just as good. Pick a model **class**, not a brand: vendors rename and reprice models often, so check the current lineup and prices on each vendor's pricing page before setting budgets.

## 1. Model classes

| Class | Examples (as of the playbook's last review; verify current names) | Good at | Relative cost |
|-------|-------------------------------------------------------------------|---------|---------------|
| **Fast** | Claude Haiku; OpenAI and Google "mini/flash" tiers | Simple edits, lookups, summaries, formatting, boilerplate tests | Lowest |
| **Balanced** | Claude Sonnet; OpenAI and Google mid tiers | Most implementation, bug fixes, refactors, test writing | Medium |
| **Frontier** | Claude Opus; the top OpenAI and Google tiers | Architecture, threat models, tricky debugging, security review, ambiguous requirements | Highest |

## 2. Routing table

| Work | R0 | R1 | R2 | R3 |
|------|----|----|----|----|
| Discovery interview, proposal, clarify | — | Balanced | **Frontier** | **Frontier** |
| Design + threat model, analyze | — | Balanced | **Frontier** | **Frontier** |
| Task breakdown | — | Balanced | Balanced (Frontier if > 8 tasks) | **Frontier** |
| Build (per task) | Fast / Balanced | Balanced | Balanced (Frontier for auth, crypto, money, concurrency tasks) | n/a (runbook only) |
| Tests | Fast | Balanced | Balanced | — |
| Verify, review, secaudit | — | Balanced | **Frontier**, in a **fresh session** | **Frontier** |
| Docs, summaries, handoff, retro | Fast | Fast | Balanced | Balanced |

**Rule of thumb:** *decide* with the frontier model, *execute* with the balanced one. Never downgrade the model for security review or threat modelling to save money: those are the cheapest places to catch the most expensive mistakes.

## 3. How to switch
- **Claude Code:**
  - `/model` (or `claude --model <alias>`); aliases include `haiku`, `sonnet`, `opus` and **`opusplan`**, which uses Opus in plan mode and Sonnet for execution. That's this table's default in one setting.
  - Aliases move to newer versions over time. Pin a full model name if you need reproducibility (e.g. for evals).
- **Codex / Gemini CLI:** use their model flags or settings (check `--help`).
- **Chat tools:** pick the model in the model selector.

The AI may *recommend* a switch (AGENTS.md §2). It never assumes it has switched.

## 4. Cost levers (in order of impact)
1. **Risk tiers:** R0 and R1 skip most of the process. Don't escalate small changes.
2. **Routing** (above): most tokens go to building, so build with the balanced class.
3. **Short, focused sessions:**
   - one change per session; `ai-handoff` → new session → `ai-resume`, instead of one all-day session
   - `/compact` when a session gets long
   - long sessions re-send more history with every message
4. **Point, don't paste:** reference files and line ranges; don't paste whole files or logs.
5. **Prompt caching** is automatic for the stable start of a session (the rules). Avoid editing CLAUDE.md or AGENTS.md mid-session.
6. **Budgets:**
   - set per-person or per-team spend limits in the vendor console
   - Claude Code shows session cost with `/cost` (on API billing) and supports `--max-budget-usd` in print mode
   - review spend per merged PR in the pilot scorecard
7. **Automated AI review** (`ai-playbook-ai-review.yml`): label only R2+ PRs, instead of reviewing every push.

## 5. Plans and data
Use business or enterprise plans whose data isn't used for training, ideally with SSO and admin spend controls (`governance/AI_USAGE_POLICY.md`). Consumer plans are not approved for company code.

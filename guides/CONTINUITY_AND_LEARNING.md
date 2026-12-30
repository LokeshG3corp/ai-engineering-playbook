# Continuity and Learning Guide (AI and human reference)

> Two goals:
> 1. **Continuity:** any model or tool (Claude ↔ GPT/Codex ↔ Gemini ↔ Copilot ↔ a teammate) can pick up any task mid-way with **no loss**, even if a session dies from usage limits.
> 2. **Learning:** the team's AI measurably improves over time through a **bounded, human-approved, recursive self-improvement loop**.

---

## Part A: Continuity and model portability

### A1. Why work gets lost when you switch models
| Cause | Fix |
|-------|-----|
| The plan lives only in chat history | Plan lives in `openspec/changes/<id>/` |
| Decisions and answers are only in chat | `DECISIONS.md` + proposal Clarifications |
| "Where was I?" is only in the model's context | **Resume packet** in `PROGRESS.md`, updated after **every** task |
| Lessons sit in one vendor's private memory | `LEARNINGS.md` in the repo |
| Commands exist only in one tool | The same `ai-*` prompts installed for Claude, Codex and Gemini, and pasteable anywhere |
| Uncommitted half-done work | Small tasks + checkpoint commits (if allowed) |

### A2. The resume packet (top of `docs/ai/PROGRESS.md`; overwritten at every checkpoint)
```
## Resume packet  (updated: 2026-12-29 14:05 UTC by Claude Code / opus)
- Change: openspec/changes/add-order-cancellation   Phase: build   Tier: R2
- Last completed: T4 [US1] ownership check (ORD-5) — verified L3 (npm test -- orders: 14 passed)
- Next: T5 [US1] cancel UI button + states (ORD-3) — files: client/src/OrderStatus.jsx
- Branch: feat/add-order-cancellation   WIP commits allowed: yes   Uncommitted: none
- Open questions: none   Blockers: none
- Verify: npm test -- orders ; npm run lint
```

### A3. Checkpoint protocol (after every task, not just at session end)
1. Tick the task in `tasks.md`.
2. Update the resume packet.
3. Record any ADRs and lessons from the task.
4. If WIP commits are allowed: `git commit -m "wip(<change-id>): T<n> <summary>"` on the feature branch.

### A4. Switching models (e.g. the Claude limit ran out → continue in Codex or ChatGPT)
**Human:**
1. Open the new tool in the same repo. Agentic CLIs (Codex, Gemini) load the rules automatically after the global install.
2. Run `ai-resume`:
   - Claude Code: `/ai-resume`
   - Codex CLI: its prompt command for `ai-resume`
   - Gemini CLI: `/ai-resume`
   - chat tools: paste `prompts/ai-resume.md`
3. Check that it states the same "Next" as the resume packet.

**AI taking over:**
1. Read AGENTS.md, then the resume packet, then the change folder, ADRs and active learnings.
2. **Re-verify the last completed task** (run its tests). Never trust "done" blindly.
3. Continue from *Next*. Don't re-plan or re-ask questions already answered in Clarifications.
4. Add a log line: `takeover: <tool/model> from <tool/model>`.

**Chat-only tools** (ChatGPT web etc.) can't edit the repo. They output ready-to-paste updates for tasks.md, PROGRESS and DECISIONS, and the human applies them.

### A5. Writing portable artifacts
- Standard Markdown (Mermaid is fine). No tool-specific syntax, no "as discussed above".
- Each file stands alone: a model that reads only `changes/<id>/` + the resume packet can continue.
- Use paths relative to the repo root, never absolute machine paths.

---

## Part B: Learning loop (bounded recursive self-improvement)

```
   ┌────────── CAPTURE (during work) ◀── human correction · failed test/build · review defect ·
   │                                       stop condition · wrong assumption · rework · gotcha
   ▼
 LEARNINGS.md  ──▶ RECALL (session start + before working in an area)
   │
   ▼
 CONSOLIDATE (ai-retro: after each archived change / weekly)
   ├─ merge duplicates, count hits, retire stale lessons
   ├─ measure: rework · post-approval questions · review defects · drift · verification level
   ▼
 PROMOTE (human approves)
   ├─ project rule  → PROJECT_BRIEF "Project rules for AI"      (hits ≥ 2 or high impact)
   └─ team rule     → PLAYBOOK_PROPOSALS.md → PR to the kit → everyone's next install
   ▲
   └──────────── better rules → fewer mistakes → measured again in the next retro
```

### B1. Lesson format (`docs/ai/LEARNINGS.md`)
```
### L-007: Restart both dev servers after server changes
- Date: 2026-12-29   Status: active   Scope: project   Hits: 2   Area: dev-env
- Trigger: human correction ("UI still shows old API response")
- What happened: only the API was restarted; Vite proxy kept a stale connection
- Rule: WHEN server code changes, ALWAYS restart both the API (3000) and Vite (5173) before verifying.
- Evidence: session 2026-12-20, session 2026-12-29
```

### B2. Capture rules
- Capture **immediately** when a trigger happens. Don't wait for the end of the session.
- Make the rule **actionable and checkable** ("Always run X before Y"), not vague ("be careful").
- Search first. If a similar lesson exists, increment `Hits` and add evidence instead of duplicating it.
- No secrets, PII or customer data in lessons.

### B3. Recall rules
- At session start: read every `Status: active` rule.
- Before touching an area: search LEARNINGS by area and keywords.
- When a lesson drives a decision, cite it (`per L-007`).

### B4. Consolidation and metrics (`ai-retro`)
For the change just archived (or the last week), the retro produces:

| Metric | Meaning |
|--------|---------|
| Rework events | Code changed again because of an AI mistake |
| Post-approval questions | Ambiguities found after the plan was approved (a discovery gap) |
| Review defects | Issues found in human or AI review |
| Drift events | Out-of-scope changes caught |
| Verification level | Highest level reached versus the tier minimum |
| Stop conditions hit | And why |

Then:
- merge duplicates and retire stale lessons (`Status: retired`, with the reason)
- propose promotions
- write the retro summary at the end of LEARNINGS (under `## Retros`)

### B5. Promotion (always human-approved)
- **Project rule:** add it to `PROJECT_BRIEF.md → Project rules for AI` and set the lesson to `Status: promoted`.
- **Team rule** (applies beyond this repo): write the proposal to `docs/ai/PLAYBOOK_PROPOSALS.md`, with the target file in the kit, the exact proposed text, the evidence and the expected effect. A human opens a PR to the kit repo, and everyone gets it on their next `git pull` + install.

### B6. Guardrails (what makes the self-improvement *bounded*)
- Lessons can **only add caution or project specifics**. They can never relax AGENTS.md §0, the security rules or the approval gates.
- The AI **never edits** AGENTS.md, the playbook library or rule files. It proposes; humans merge.
- Each promotion needs evidence (at least 1 incident, normally 2 or more).
- Retire lessons that conflict with accepted ADRs, or that haven't been relevant for 6 months.
- Tool-private memories (e.g. Claude auto-memory) may hold personal preferences, but **project knowledge goes in the repo**, so every model and every teammate learns it.

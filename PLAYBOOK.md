# The AI Engineering Playbook (v3)

**For:** every engineer, tester and tech lead on the team who uses AI assistants (Claude Code, Codex, Gemini, ChatGPT, Cursor, Copilot, …) on real product code.

**What it gets you:** AI that classifies every request, **interviews you until the plan is solid**, works **spec-first** (OpenSpec format + Spec Kit rigour), **records its decisions**, **learns from its mistakes**, stays on task, builds secure and clean code by default, proves its work, and leaves a trail that **any person or any AI model** can resume from.

> **The one rule:** *The AI writes the code. You own the outcome.* Nothing gets merged that a human hasn't read, understood and verified.

**Install:** see [TEAM_QUICKSTART.md](TEAM_QUICKSTART.md) (5 minutes, once per machine).

---

## Contents
1. [How the system works](#1-how-the-system-works)
2. [How your prompt is processed](#2-how-your-prompt-is-processed)
3. [The discovery interview](#3-the-discovery-interview)
4. [Spec-Driven Delivery (SDD)](#4-spec-driven-delivery-sdd)
5. [Decisions, lessons and continuity](#5-decisions-lessons-and-continuity)
6. [Daily workflow and commands](#6-daily-workflow-and-commands)
7. [What to say to the AI: the instruction cookbook](#7-what-to-say-to-the-ai-the-instruction-cookbook)
8. [Security: what humans must do](#8-security-what-humans-must-do)
9. [Testing and clean code](#9-testing-and-clean-code)
10. [Team rules](#10-team-rules)
11. [Spotting and correcting drift](#11-spotting-and-correcting-drift)
12. [Anti-patterns](#12-anti-patterns)
13. [FAQ](#13-faq)

---

## 1. How the system works

| AI failure | What fixes it |
|------------|---------------|
| Guesses what you want | **Discovery interview** before planning; **specs** with testable scenarios, approved before code |
| Treats every task the same | **Intake + risk tiers R0–R3**: process scales with risk |
| Over-engineers | **Constitution gates** (simplicity, anti-abstraction, integration-first) + complexity tracking |
| Wanders off scope | Scope fence, parking lot, drift checks, stop conditions |
| Forgets why things were done | **Decision log (ADRs)**, written by the AI as it decides |
| Repeats the same mistakes | **Learning loop**: lessons captured, recalled every session, promoted into rules |
| Loses everything when the tool hits its limit | **Resume packet** after every task; any model continues with `ai-resume` |
| Happy-path, insecure code | Security non-negotiables, threat models, abuse scenarios, OWASP-aligned guide, security checklist |
| Messy code, weak tests | CLEAN_CODE and TESTING_GUIDE; tests named after scenarios and proven to fail |
| False "it works" | Verification ladder L0–L5, with a minimum per tier; read-only `ai-verify` against the spec |
| Burning tokens on rules | The **compact core** loads **once per session** (~3k tokens); detail loads only when a task needs it |

**Two layers:**
- **The playbook library** is installed once per machine at `~/.ai-playbook/` and loaded by every session automatically.
- **Project memory** lives in each repo and is committed: `docs/ai/` (brief, decisions, learnings, progress) and `openspec/` (specs and changes).

---

## 2. How your prompt is processed

```
 Your prompt  (rules already loaded once at session start)
     │
     ▼
 SESSION START ─ read resume packet + active lessons (re-verify if another model did the last task)
     ▼
 INTAKE ── type · risk tier · clarity · security triggers
     │       prints:  Intake: type=feature | risk=R2 (auth) | workflow=SDD | change=add-order-cancel | lenses=…
     ▼
 R0 → just do it
 R1 → discovery (short) → plan playback ✋ → fast-forward change → build
 R2 → discovery → proposal ✋ → clarify → design + threat model ✋ → tasks ✋ → analyze → build → verify
 R3 → runbook only (a human executes)
     ▼
 Build task by task → verify (L0–L5) → ADRs + lessons → checkpoint resume packet → report
```

### Risk tiers

| Tier | Examples | AI does | You do |
|------|----------|---------|--------|
| **R0** | typo, copy text, comment | Fixes it, lint/build, one-line report | Glance at the diff |
| **R1** | small feature/change in one module | Short discovery → plan playback → **fast-forward change** (proposal + delta + tasks) → build → tests | Answer the questions, approve the plan, review the diff |
| **R2** | auth, payments, PII, schema, public API, uploads, user URLs, infra, dependencies, more than 8 files | Full discovery → **full SDD**, stopping at proposal, design and tasks → build → verify → security review | **Approve each phase**, review the threat model, second reviewer on the PR |
| **R3** | production data, irreversible operations, incidents, IAM | **Won't execute.** Writes a runbook | A human executes it, with two-person review |

**Watch the `Intake:` line.** It's your 2-second check. If it's wrong, say *"This is R2"* or *"R0, just do it"*. Your correction wins (the AI will tell you if you're downgrading a real security trigger).

---

## 3. The discovery interview

**For people who just type a request.** You don't need to know any commands. When you ask for a feature or change (R1+), the AI won't plan or code until it understands it:

1. It reads the code first, so it doesn't ask what the repo already answers.
2. It asks **≤ 5 questions per round**, most important first. Each is **multiple-choice with a recommended option** and the reason (e.g. *"Who can cancel? A) the customer only (recommended: matches the current auth model) B) customer + admin C) …"*).
3. It covers 14 areas as needed: goal, users and roles, scope and non-goals, data, business rules, edge cases, errors, security and abuse, integrations, UX states, performance, compatibility and migration, rollout, and what "done" means.
4. It stops asking when the exit criteria are met (no open blocking question), or when you say *"use your recommendations"*. In that case it records the defaults as assumptions.
5. It **plays the plan back**: goal, scope, out of scope, key rules, risks, tasks. **No code until you say yes.**

Your answers are saved in the change's `## Clarifications` section, so the next model or teammate sees them too.

---

## 4. Spec-Driven Delivery (SDD)

**The spec is the source of truth: code implements it, tests prove it, reviews check against it.** We use the **OpenSpec** structure (living specs + change folders with deltas) with **Spec Kit** rigour (constitution, clarify, checklists, analyze).

```
openspec/
├── specs/<capability>/spec.md        CURRENT TRUTH: how the system behaves today
└── changes/<change-id>/              ONE PROPOSED CHANGE
    ├── proposal.md                   why · what changes · impact · user stories (P1 = MVP) · clarifications
    ├── specs/<capability>/spec.md    DELTA: ADDED / MODIFIED / REMOVED / RENAMED requirements
    ├── design.md                     constitution check · data · contracts · threat model · rollout
    ├── tasks.md                      phased tasks, [P] parallel, [US1] story links, coverage table
    └── checklists/requirements.md    is every requirement clear, testable and complete?
```

| Phase | Command | Your review question |
|-------|---------|----------------------|
| **Explore** (optional) | `/ai-explore` | *Do we understand the problem and the options?* |
| **Propose** | `/ai-propose` | *Is this what we want? Are the error and abuse scenarios there? Is out-of-scope right?* |
| **Clarify** | `/ai-clarify` | *Are the answers recorded? Is anything still `[NEEDS CLARIFICATION]`?* |
| **Design** | `/ai-design` | *Simplest design? Does it reuse what we have? Are the gates passed and the security risks covered?* |
| **Breakdown** | `/ai-breakdown` | *Is every scenario covered by a task and test? Is the MVP slice first?* |
| **Analyze** | `/ai-analyze` | Read-only consistency report: fix CRITICAL findings before building |
| **Build** | `/ai-build` | *Does each diff match its task? Are the tests real?* |
| **Verify** | `/ai-verify` | *Does the code do what the spec says, with evidence?* |
| **Archive** | `/ai-archive` | After merge: the deltas are merged into `openspec/specs/`, and the change moves to `archive/` |

**Example requirement (delta):**
```markdown
## ADDED Requirements
### Requirement: Customer cancels own order [ORD-1]
WHEN a customer cancels their own order within 5 minutes of placing it, THE SYSTEM SHALL set its status to "cancelled".

#### Scenario: Cancel within the window
- GIVEN an order placed 2 minutes ago by customer A
- WHEN customer A cancels it
- THEN the status is "cancelled"

#### Scenario: Abuse: another customer's order
- GIVEN an order belonging to customer B
- WHEN customer A tries to cancel it
- THEN the system responds 404 and does not reveal that the order exists
```

- **R1 fast-forward:** proposal + delta + tasks in one go, with one approval.
- **No spec drift:** if reality differs from the spec, the AI updates the change first (and records an ADR), and tells you. If it changes behaviour or scope, it stops and asks.
- **Existing code without specs:** the capability's baseline spec is written the first time a change touches it.
- **Using the OpenSpec CLI?** The AI uses `/openspec-*` or `openspec` commands for the file mechanics, but the playbook's gates, ADRs, lessons and security rules still apply (`guides/OPENSPEC_CLI.md`). Repos already on **Spec Kit** keep `.specify/` and `/speckit.*`, and the same rules apply.

---

## 5. Decisions, lessons and continuity

### Decision log: `docs/ai/DECISIONS.md` (the "why")
The AI reads it before deciding and records an ADR whenever it or you choose between approaches, add a dependency, set a convention, make a schema/API choice, accept a risk, or deviate from the spec. Its own ADRs are `proposed` until a human marks them `accepted`. Old ADRs are never rewritten, only superseded. **Your part:** review the `proposed` ones (at PR time is fine), and record your own decisions with `/ai-decide "We'll use Zod for validation"`.

### Learning loop: `docs/ai/LEARNINGS.md` (self-improvement)
| Step | What happens |
|------|--------------|
| **Capture** | When you correct the AI, a test or build fails because of its change, or it finds a gotcha, it writes a lesson: trigger, rule, evidence |
| **Recall** | Every session reads the active lessons before acting, and reports which ones it applied ("hits") |
| **Consolidate** | `/ai-retro` merges duplicates, retires stale lessons, and measures rework and escaped defects |
| **Promote** | Lessons that keep coming back are proposed as **project rules** (PROJECT_BRIEF) or **kit improvements** (`PLAYBOOK_PROPOSALS.md`, then a PR to the kit). A human approves every promotion |

Guardrails: lessons can only add care. They never relax a rule or a security control. The AI never edits the kit, and lessons never contain secrets or personal data.

### Continuity: switch models or tools without losing work
After **every task**, the AI updates the **resume packet** at the top of `docs/ai/PROGRESS.md`: goal, active change, last verified task, next task, open questions, branch state, blockers. If Claude hits its usage limit:
- **Codex:** `/prompts:ai-resume` · **Gemini CLI:** `/ai-resume` · **ChatGPT / Claude.ai:** upload `PROGRESS.md` + the change folder and paste the `ai-resume` prompt.
- The new model **re-verifies the last finished task** before continuing, and doesn't trust "done" without evidence.
- Chat tools return file updates as paste-ready blocks: paste them and commit.

---

## 6. Daily workflow and commands

### Starting the day / picking up work
| Situation | Command |
|-----------|---------|
| New repo (first time) | `/ai-init` |
| Continue where you, a teammate or another AI left off | `/ai-resume` |
| New feature | **Just describe it**, or `/ai-propose <feature>` |
| Anything | `/ai-task <request>`, or just type |

### Full command list
(In Codex, the commands are `/prompts:ai-…`. In chat tools, paste the matching file from `~/.ai-playbook/prompts/`.)

| Command | Use when |
|---------|----------|
| `/ai-explore` | Investigate or think before committing to anything |
| `/ai-propose` → `/ai-clarify` → `/ai-design` → `/ai-breakdown` → `/ai-analyze` → `/ai-build` → `/ai-verify` → `/ai-archive` | Feature delivery (SDD) |
| `/ai-decide` | Record or evaluate a decision |
| `/ai-learn` · `/ai-retro` | Record a lesson · consolidate lessons and propose improvements (e.g. at the end of a sprint) |
| `/ai-bugfix <bug>` | Bug: reproduce → root cause → spec scenario → regression test → fix → lesson |
| `/ai-refactor <what>` | Behaviour-preserving cleanup |
| `/ai-testplan` · `/ai-tests` | Test design, then test writing (proven to fail when the code breaks) |
| `/ai-threat-model` · `/ai-secaudit` | Security analysis or audit |
| `/ai-review` · `/ai-prodcheck` | Before opening or approving a PR, or before release |
| `/ai-drift` | The AI seems off-track |
| `/ai-handoff` | End of a session: syncs the change, ADRs, lessons and the resume packet |

---

## 7. What to say to the AI: the instruction cookbook

### 7.1 A good request answers G-C-S-C-D
(The discovery interview fills in whatever you leave out, but the more you give, the fewer questions it asks.)

| | Element | Example |
|---|---------|---------|
| **G** | Goal: the user-visible outcome | "Customers can cancel an order within 5 minutes." |
| **C** | Context | "Orders are in `server/routes/orders.js`; ~30 support tickets a week." |
| **S** | Scope: in and out | "Backend + customer UI. Admin and refunds out of scope." |
| **C** | Constraints | "No new deps. Existing JWT auth. Keep cancelled orders." |
| **D** | Done | "Other user's order → 404; after 5 min → 409." |

### 7.2 Bad vs. good
| ❌ Vague | ✅ Specific |
|---|---|
| "Add order cancellation and just code it." | "Customers can cancel their own order within 5 min. Backend + customer UI; admin and refunds out of scope. No new deps." (then answer the questions) |
| "Fix the login bug." | "/ai-bugfix Login 500s when the email has uppercase letters. Repro: sign up `A@x.com`, log in `a@x.com`. Expected: success." |
| "Make it faster." | "`/api/menu` p95 is ~2 s against a 300 ms budget. Measure first and find the cause with evidence. Don't change the response shape." |
| "Clean up this file." | "/ai-refactor `cart.js` with no behaviour change. Tests unchanged. Separate commit." |
| "Is this secure?" | "/ai-secaudit `server/routes/`, focusing on IDOR, validation and mass assignment." |
| "Use Redis I guess." | "/ai-decide Should we cache the menu in Redis or in memory? Compare them and recommend one." |

### 7.3 Phrases that work
**Discovery:** "Use your recommendations for the rest." · "Ask me about edge cases too." · "Play the plan back before you start."
**Specs:** "Add an abuse scenario for each requirement." · "That's implementation detail; move it to the design." · "Which requirement does this task implement?" · "Run `/ai-analyze`."
**Design:** "Two options with trade-offs, and recommend one." · "What existing pattern are you reusing?" · "Does this pass the simplicity gate?" · "Record that as an ADR."
**Security:** "Threat-model this first." · "What if I change the ID in the URL?" · "Can the client set `role`, `price` or `tenantId`?" · "What if two requests hit this at the same moment?" · "Show me the authz check, with file:line." · "Is this package real and maintained? Show the evidence."
**Building:** "One task at a time, tests first." · "Stay in scope; parking lot for the rest." · "Update the spec before you change the behaviour."
**Verifying:** "Run `/ai-verify`." · "What verification level per scenario? Show the output." · "Did you change or skip any test?"
**Memory:** "Remember that as a lesson." · "Checkpoint the resume packet." · "/ai-handoff"

### 7.4 Context tips
Point to files rather than pasting blobs. Paste exact errors and the command that produced them. Link the ticket. Say what you've already tried. **Never paste** secrets, `.env` values, tokens or customer data.

---

## 8. Security: what humans must do
1. Fill in the brief's security fields: auth model, data classification, compliance.
2. **Review every R2 threat model and abuse scenario.** You know the business abuse cases best.
3. A second reviewer for auth, payments, migrations, CI/CD and infra.
4. 🔴 Critical/High findings block release; rotate any exposed secret **immediately**.
5. No production access or credentials for AI agents.
6. Approve dependencies consciously. AI tools sometimes suggest packages that don't exist, and attackers register those names. This includes CLIs like OpenSpec: install them from the official package, never via a random piped script.
7. If the AI reports instructions hidden in a file or issue, treat that content as hostile.
8. Turn on the pipeline controls: secret scanning, dependency scanning, SAST, branch protection.

---

## 9. Testing and clean code
- Every requirement scenario has at least one test **named with its ID** (e.g. `[ORD-1] rejects another customer's order`). Tests cover boundaries, invalid input and authz/abuse cases.
- `/ai-tests` must **prove each test fails when the code is broken**, and must never weaken a test.
- Flaky tests get a root cause, not retries.
- Clean-code defaults: small functions, honest names, no magic values, errors never swallowed, dependencies pointing inward, formatter and linter clean, separate commits for refactors and behaviour changes.

---

## 10. Team rules
1. Every developer runs the **global install**. Every repo commits its **project memory** (`docs/ai/`, `openspec/`) and runs the **enforced CI gates** with branch protection (`ai-enforce`, `guides/ENFORCEMENT.md`). Nobody bypasses a failing gate; fix it, or escalate with an ADR.
2. **No R1+ feature without an approved plan or change**, and no R2 code before design approval.
3. PRs use the PR template: change link, scenario → test table, ADRs, risk tier, rollback. R2+ needs SECURITY_REVIEW, a second reviewer, and an independent AI review (a fresh-session `/ai-review`, or the `ai-review` label).
4. `proposed` ADRs are reviewed in the PR that introduces them. Changes are archived after merge.
5. Run `/ai-retro` at least once per sprint per active repo. Promote or retire lessons.
6. No production access for AI agents.
7. **Data policy and approved tools:** follow `governance/AI_USAGE_POLICY.md` (approved tools and plans, data classes, incident steps).
8. **Model choice:** follow `guides/MODEL_ROUTING.md` (frontier model for R2+ design and security, balanced for building, fast for R0 and docs).
9. **Opt-outs:** any setting, gate or rule switched off follows `guides/CONFIGURATION.md` and has an ADR with *Risk accepted by* and a review date. Production repos set `AI_GATES_LOCKED=true`.
10. **Launch bar:** before a product's first beta or GA release, run `ai-launchcheck` against `guides/PRODUCTION_BASELINE.md`; every ⛔ is fixed or accepted by a named human in an ADR.
11. **Oversight:** leads review the project memory on a schedule: every PR (spec, ADRs, lessons, gates), weekly (`LEARNINGS.md`, proposed ADRs, parking lot), every sprint (`ai-retro`), monthly (playbook proposals, evals) and quarterly (`ai-launchcheck`). After any install or update, restart AI sessions or run `ai-sync`, and review code written without the rules.
12. **Changing the playbook:** by PR to the kit repo only, ideally from a `PLAYBOOK_PROPOSALS.md` entry backed by real evidence, and only after the eval suite passes (`evals/`). Keep the files tight.

---

## 11. Spotting and correcting drift
**Warning signs:** no `Intake:` line · code before the plan was approved · no questions on a vague feature request · files changing that you didn't expect · "while I'm here…" · new libraries without an ADR · a third retry of the same thing · tests being edited · a diff far bigger than the task · a stale resume packet.

| Situation | Say |
|-----------|-----|
| Drifting | "Stop. `/ai-drift`." |
| Coding without a plan | "Stop. Interview me and propose a change first." |
| Scope creep | "Revert X and Y. Parking lot." |
| Looping | "Stop. Root cause with evidence first." |
| Hallucination | "Show me where that is defined." |
| A decision not recorded | "Record that decision with `/ai-decide`." |
| The same mistake again | "Check LEARNINGS.md. Why wasn't L-00x applied?" |
| Long, sloppy session | `/ai-handoff`, then a fresh session and `/ai-resume` |

---

## 12. Anti-patterns
| ❌ | ✅ |
|----|----|
| "Build the whole feature" in one prompt, no questions | Let the interview run → plan playback → build task by task |
| Code first, spec "later" | Spec first; code follows |
| Decisions only in chat | `/ai-decide`; ADRs in the repo |
| Correcting the AI and moving on | "Remember that as a lesson." |
| Work state only in a chat window | The resume packet is updated after every task, and committed |
| Accepting "it should work" | "Verification level? Show the output." |
| Fixing tests to go green | Fix the code |
| One session all day | `/ai-handoff`, then restart and `/ai-resume` |
| Downgrading R2 "to save time" | The gates take minutes. Breaches take months. |
| Merging code you don't understand | Ask for an explanation, or simplify it |

---

## 13. FAQ
**Do I have to do anything per session?** No. After the global install, every new session loads the playbook. Just restart sessions that were already open.

**I don't use commands. Does it still work?** Yes. Type normally: the rules loaded at session start apply to every prompt, and feature requests trigger the discovery interview.

**Is SDD too heavy for small things?** No. R0 needs no spec, and R1 is one fast-forward step with one approval. Full SDD is only for R2/R3.

**Do I need the OpenSpec CLI?** No. The playbook works on plain Markdown in the same layout. The CLI is optional (`--with-openspec`) for people who like its commands and validation.

**What if my Claude limit runs out mid-feature?** Open Codex, Gemini or ChatGPT in the same repo and run `ai-resume`. The resume packet, the change files, the ADRs and the lessons are all in the repo.

**Will the AI change my personal `~/.claude/CLAUDE.md` or settings?** The installer edits only its marked block and its own deny rules. Everything else is preserved and backed up.

**Where do repo-specific rules go?** `docs/ai/PROJECT_BRIEF.md` → *Project rules for AI* (committed, shared). Lessons that prove themselves get promoted there.

**What if the AI ignores the rules?** Say *"Re-read AGENTS.md §0–§5 and redo the intake."* If it keeps happening in a very long session, run `/compact` (Claude Code reloads the rules afterwards) or start a new session.

**Does this guarantee secure, bug-free code?** No. It makes the safe path the default, makes risk visible and forces evidence. Human review and CI checks are still required.

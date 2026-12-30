---
description: Capture a lesson right now (a correction, gotcha or mistake) in the shared self-improvement memory
argument-hint: <what should be remembered>
---
Capture this lesson: $ARGUMENTS

1. Open `docs/ai/LEARNINGS.md` (create it from `{{PB}}/templates/LEARNINGS.md` if it's missing).
2. Search for an existing lesson on the same topic. If one exists, increment `Hits`, add the evidence, and sharpen the rule if needed.
3. Otherwise add `L-NNN`: trigger, what happened, an **actionable rule** ("WHEN X, ALWAYS/NEVER Y"), scope (project/team), area keywords, evidence (session date, change ID, file:line).
4. Guardrails: no secrets or PII; the lesson must not relax any team rule or security control.
5. Update the *Active rules* table, and show me the entry. If it's team-wide, ask whether to add it to `docs/ai/PLAYBOOK_PROPOSALS.md`.

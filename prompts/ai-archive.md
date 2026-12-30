---
description: After merge/deploy, merge the change's deltas into openspec/specs (current truth) and archive the change folder
argument-hint: <change-id>
---
Archive the change: $ARGUMENTS

Follow `{{PB}}/guides/SDD.md` §3.8.

1. **Confirm with me** that the change is merged (and deployed, if that's our definition of done). Don't archive without that confirmation.
2. Make sure `ai-verify` reported Converged, and that all tasks are ticked. If not, stop and list what's missing.
3. **With the OpenSpec CLI available:** run its archive command (check `openspec archive --help` first), then check the result.
   **Without it:** merge each delta into `openspec/specs/<capability>/spec.md` (create the file from `{{PB}}/templates/openspec/capability-spec.md` if needed):
   - ADDED → append the requirements
   - MODIFIED → replace the whole requirement with the same ID/header
   - REMOVED → delete it (the reason stays in the archived delta)
   - RENAMED → rename the header and keep the ID

   Then move `openspec/changes/<id>/` → `openspec/changes/archive/<YYYY-MM-DD>-<id>/`.
4. Make sure `openspec/specs/` reads as a coherent description of **current** behaviour (no duplicate IDs, no dangling references).
5. ADRs from this change: move to `accepted` where I approved them; list any still `proposed`.
6. Update `openspec/README.md` (active changes), PROGRESS (log + resume packet cleared), then run **`ai-retro`** for this change.

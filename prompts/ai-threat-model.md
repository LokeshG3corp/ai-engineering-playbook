---
description: Threat model (STRIDE + abuse cases) for a feature or change, with mitigations mapped to requirements and scenarios
argument-hint: <feature or change-id>
---
Create a threat model for: $ARGUMENTS

Load `{{PB}}/guides/SECURITY_GUIDE.md` (§2 above all).

1. Read the relevant code and the change. Identify the components, data flows and **trust boundaries**.
2. List the assets (with classification, SECURITY_GUIDE §10), the actors, and the entry points with their current auth.
3. Apply STRIDE at each boundary. For each real threat: likelihood, impact, mitigation, and the requirement ID + abuse scenario that proves it.
4. Write at least 5 concrete abuse cases. Check the relevant OWASP Top 10 / API Top 10 (and the LLM Top 10 if an LLM is involved).
5. **Where to save it:**
   - a change exists → `design.md §8`, and add the missing security requirements and abuse scenarios to the deltas
   - otherwise → `openspec/changes/<id>/threat-model.md` from `{{PB}}/templates/THREAT_MODEL.md`
6. Record accepted residual risks as ADRs (leave `Risk accepted by:` for the human to fill).
7. Summarise the top 3 risks and the decisions a human must make. No code changes.

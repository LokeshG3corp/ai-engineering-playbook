# Fallback for claude_settings.js when Node is not installed (same arguments and behaviour).
# Adds the deny-list and removes the old per-prompt hook (rules load once per session, no hook).
import json, os, shutil, sys

mode, file, hook_cmd, kit_settings = sys.argv[1:5]
MARK = ".ai-playbook/hooks/intake-reminder.md"

s = {}
if os.path.exists(file):
    raw = open(file, encoding="utf-8").read().strip()
    if raw:
        s = json.loads(raw)
    if not os.path.exists(file + ".bak-ai-playbook") and MARK not in raw:
        shutil.copyfile(file, file + ".bak-ai-playbook")
kit_deny = json.load(open(kit_settings, encoding="utf-8")).get("permissions", {}).get("deny", [])

hooks = s.setdefault("hooks", {})
groups = [g for g in hooks.get("UserPromptSubmit", [])
          if not any(MARK in str(h.get("command", "")) for h in g.get("hooks", []))]
perms = s.setdefault("permissions", {})
deny = perms.get("deny", [])

if mode == "add":

    deny += [r for r in kit_deny if r not in deny]
else:
    deny = [r for r in deny if r not in kit_deny]

if groups: hooks["UserPromptSubmit"] = groups
else: hooks.pop("UserPromptSubmit", None)
if not hooks: s.pop("hooks")
if deny: perms["deny"] = deny
else: perms.pop("deny", None)
if not perms: s.pop("permissions")

os.makedirs(os.path.dirname(file), exist_ok=True)
with open(file, "w", encoding="utf-8") as f:
    json.dump(s, f, indent=2)
    f.write("\n")

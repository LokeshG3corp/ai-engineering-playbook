// Merge / unmerge the playbook's deny-list into a Claude Code settings.json, and remove the per-prompt hook
// that playbook versions <= 3.0 added (rules now load once per session via CLAUDE.md, no hook).
// Usage: node claude_settings.js <add|remove> <settings.json> <hookCommand> <kit settings.json>
const fs = require('fs');
const path = require('path');
const [, , mode, file, hookCmd, kitSettings] = process.argv;
const MARK = '.ai-playbook/hooks/intake-reminder.md';

let s = {};
if (fs.existsSync(file)) {
  const raw = fs.readFileSync(file, 'utf8').trim();
  if (raw) s = JSON.parse(raw);
  if (!fs.existsSync(file + '.bak-ai-playbook') && !raw.includes(MARK)) fs.copyFileSync(file, file + '.bak-ai-playbook');
}
const kitDeny = ((JSON.parse(fs.readFileSync(kitSettings, 'utf8')).permissions) || {}).deny || [];

s.hooks = s.hooks || {};
let groups = (s.hooks.UserPromptSubmit || []).filter(
  (g) => !(g.hooks || []).some((h) => String(h.command || '').includes(MARK))
);
s.permissions = s.permissions || {};
let deny = s.permissions.deny || [];

if (mode === 'add') {

  for (const r of kitDeny) if (!deny.includes(r)) deny.push(r);
} else {
  deny = deny.filter((r) => !kitDeny.includes(r));
}

if (groups.length) s.hooks.UserPromptSubmit = groups; else delete s.hooks.UserPromptSubmit;
if (!Object.keys(s.hooks).length) delete s.hooks;
if (deny.length) s.permissions.deny = deny; else delete s.permissions.deny;
if (!Object.keys(s.permissions).length) delete s.permissions;

fs.mkdirSync(path.dirname(file), { recursive: true });
fs.writeFileSync(file, JSON.stringify(s, null, 2) + '\n');

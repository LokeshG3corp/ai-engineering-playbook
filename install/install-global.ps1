<#
.SYNOPSIS
  Installs the AI Engineering Playbook for EVERY session on this machine (all repos, all new sessions).

.DESCRIPTION
  1. Copies the playbook library to  %USERPROFILE%\.ai-playbook   (the master location)
  2. Claude Code : managed block in ~/.claude/CLAUDE.md, /ai-* commands in ~/.claude/commands,
                   security deny-list in ~/.claude/settings.json (no per-prompt hook: rules load once per session)
  3. Codex CLI   : managed block in ~/.codex/AGENTS.md + prompts in ~/.codex/prompts   (if Codex is detected)
  4. Gemini CLI  : managed block in ~/.gemini/GEMINI.md + /ai-* commands in ~/.gemini/commands (if detected)
  5. Optional    : -WithOpenSpec installs the OpenSpec CLI (npm, Node >= 22.20) and disables its telemetry
  Safe to rerun (updates in place). Original files are backed up once as *.bak-ai-playbook.

.EXAMPLE
  ./install/install-global.ps1                 # install / update
  ./install/install-global.ps1 -Tools claude   # only Claude Code
  ./install/install-global.ps1 -WithOpenSpec   # also install the OpenSpec CLI
  ./install/install-global.ps1 -Uninstall      # remove everything this installer added
  ./install/install-global.ps1 -NoCommands -DenySkip 'Bash(git clean -fdx:*)'   # opt-outs (see guides/CONFIGURATION.md)
  Machine defaults can live in ~/.ai-playbook.conf (key=value); flags win.
#>
param(
  [string[]]$Tools = @('claude', 'codex', 'gemini'),
  [switch]$Uninstall,
  [switch]$WithOpenSpec,                                            # also install the OpenSpec CLI (needs Node >= 22.20)
  [switch]$NoDenyList,                                              # do not add the Claude deny-list (needs an ADR)
  [string[]]$DenySkip = @(),                                        # leave these exact deny rules out
  [switch]$NoCommands,                                              # do not install the /ai-* commands
  [string]$HomeDir = [Environment]::GetFolderPath('UserProfile')   # override only for testing
)

$ErrorActionPreference = 'Stop'
# Accept both -Tools a,b and -Tools 'a,b' (install.cmd and -File pass one string)
$Tools = @($Tools | ForEach-Object { $_ -split ',' } | ForEach-Object { $_.Trim().ToLower() } | Where-Object { $_ })
$Kit     = Split-Path -Parent $PSScriptRoot
$UserDir = $HomeDir
$PBDir   = Join-Path $UserDir '.ai-playbook'
$PB      = $PBDir -replace '\\', '/'
$Utf8    = New-Object System.Text.UTF8Encoding $false
$Start   = '<!-- ai-playbook:start (managed by ai-engineering-playbook installer; edits inside this block are overwritten) -->'
$End     = '<!-- ai-playbook:end -->'
$CmdMark = '<!-- ai-playbook-managed -->'
$HookMark = '.ai-playbook/hooks/intake-reminder.md'
$ClaudeDir = Join-Path $UserDir '.claude'

# ---------- Opt-outs: ~/.ai-playbook.conf (key=value, read as data) then flags ----------
$Conf = Join-Path $UserDir '.ai-playbook.conf'
$DenyList = 'on'; $Commands = 'on'; $Skip = @()
if (Test-Path $Conf) {
  foreach ($line in [System.IO.File]::ReadAllLines($Conf)) {
    $l = $line.Trim(); if (-not $l -or $l.StartsWith('#') -or -not $l.Contains('=')) { continue }
    $k = $l.Substring(0, $l.IndexOf('=')).Trim(); $v = $l.Substring($l.IndexOf('=') + 1).Trim()
    switch ($k) {
      'tools'     { if (-not $PSBoundParameters.ContainsKey('Tools')) { $Tools = @($v -split ',' | ForEach-Object { $_.Trim().ToLower() } | Where-Object { $_ }) } }
      'deny_list' { $DenyList = $v }
      'commands'  { $Commands = $v }
      'deny_skip' { $Skip += $v }
      default     { Write-Host "  WARN   $Conf : unknown key '$k' (ignored)" -ForegroundColor Yellow }
    }
  }
}
if ($NoDenyList) { $DenyList = 'off' }
if ($NoCommands) { $Commands = 'off' }
$Skip += @($DenySkip | Where-Object { $_ })
foreach ($v in @($DenyList, $Commands)) { if (@('on', 'off') -notcontains $v) { throw "deny_list/commands must be on or off (got '$v')" } }

function Read-Text([string]$Path) { [System.IO.File]::ReadAllText($Path) }
function Write-Text([string]$Path, [string]$Text) {
  $dir = Split-Path -Parent $Path
  if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Force $dir | Out-Null }
  [System.IO.File]::WriteAllText($Path, $Text, $Utf8)
}
function Expand-Tokens([string]$Text) { $Text.Replace('{{PB}}', $PB) }
function Backup-Once([string]$Path) {
  if ((Test-Path $Path) -and -not (Test-Path "$Path.bak-ai-playbook")) {
    $t = Read-Text $Path
    if (-not ($t.Contains('ai-playbook:start') -or $t.Contains($HookMark))) { Copy-Item $Path "$Path.bak-ai-playbook" }
  }
}
function Remove-ManagedBlock([string]$Text) {
  [regex]::Replace($Text, '(?s)\r?\n?<!-- ai-playbook:start.*?<!-- ai-playbook:end -->\r?\n?', "`n").Trim()
}
function Set-ManagedBlock([string]$Path, [string]$Body) {
  Backup-Once $Path
  $existing = ''
  if (Test-Path $Path) { $existing = Remove-ManagedBlock (Read-Text $Path) }
  $block = "$Start`n$($Body.Trim())`n$End"
  if ($existing) { $out = "$existing`n`n$block`n" } else { $out = "$block`n" }
  Write-Text $Path $out
  Write-Host "  block  $Path" -ForegroundColor Green
}
function Clear-ManagedBlock([string]$Path) {
  if (-not (Test-Path $Path)) { return }
  $rest = Remove-ManagedBlock (Read-Text $Path)
  if ($rest) { Write-Text $Path "$rest`n" } else { Remove-Item $Path -Force }
  Write-Host "  clean  $Path" -ForegroundColor Yellow
}
function Get-Arr($Value) { if ($null -eq $Value) { return @() } return @($Value) }
function Test-Tool([string]$Name, [string]$Dir) {
  return ((Test-Path (Join-Path $UserDir $Dir)) -or ($null -ne (Get-Command $Name -ErrorAction SilentlyContinue)))
}

# ---------- Claude settings.json merge (hook + deny-list) ----------
function Get-KitDeny { Get-Arr ((Read-Text (Join-Path $Kit 'adapters/claude/settings.json')) | ConvertFrom-Json).permissions.deny }
function Update-ClaudeSettings([bool]$Add, $Rules = $null) {
  $path = Join-Path $ClaudeDir 'settings.json'
  $kitDeny = Get-Arr (Get-KitDeny)
  if ($null -ne $Rules) { $kitDeny = @($Rules) }
  $s = New-Object PSObject
  if (Test-Path $path) {
    $raw = (Read-Text $path).Trim()
    if ($raw) { $s = $raw | ConvertFrom-Json }
    Backup-Once $path
  }
  if ($null -eq $s.permissions) { $s | Add-Member -NotePropertyName permissions -NotePropertyValue (New-Object PSObject) -Force }
  if ($null -eq $s.hooks) { $s | Add-Member -NotePropertyName hooks -NotePropertyValue (New-Object PSObject) -Force }

  # hooks.UserPromptSubmit: remove the per-prompt hook older playbook versions added.
  # Rules now load ONCE per session via CLAUDE.md (and are reloaded by Claude Code after compaction).
  $groups = @()
  foreach ($g in (Get-Arr $s.hooks.UserPromptSubmit)) {
    $ours = $false
    foreach ($h in (Get-Arr $g.hooks)) { if ("$($h.command)" -like "*$HookMark*") { $ours = $true } }
    if (-not $ours) { $groups += $g }
  }
  $deny = @(Get-Arr $s.permissions.deny)
  if ($Add) {
    foreach ($r in $kitDeny) { if ($deny -notcontains $r) { $deny += $r } }
  } else {
    $deny = @($deny | Where-Object { $kitDeny -notcontains $_ })
  }
  if ($groups.Count -gt 0) { $s.hooks | Add-Member -NotePropertyName UserPromptSubmit -NotePropertyValue $groups -Force }
  elseif ($s.hooks.PSObject.Properties['UserPromptSubmit']) { $s.hooks.PSObject.Properties.Remove('UserPromptSubmit') }
  if ($deny.Count -gt 0) { $s.permissions | Add-Member -NotePropertyName deny -NotePropertyValue $deny -Force }
  elseif ($s.permissions.PSObject.Properties['deny']) { $s.permissions.PSObject.Properties.Remove('deny') }
  if (@($s.hooks.PSObject.Properties).Count -eq 0) { $s.PSObject.Properties.Remove('hooks') }
  if (@($s.permissions.PSObject.Properties).Count -eq 0) { $s.PSObject.Properties.Remove('permissions') }

  Write-Text $path ((ConvertTo-Json -InputObject $s -Depth 32) + "`n")
  Write-Host "  merge  $path" -ForegroundColor Green
}

function Remove-ManagedFiles([string]$Dir, [string]$Filter, [string]$Mark) {
  if (-not (Test-Path $Dir)) { return }
  foreach ($f in (Get-ChildItem $Dir -Filter $Filter)) {
    if ((Read-Text $f.FullName).Contains($Mark)) { Remove-Item $f.FullName -Force }
  }
}
function Remove-ManagedCommands {
  Remove-ManagedFiles (Join-Path $ClaudeDir 'commands') 'ai-*.md' $CmdMark
  Remove-ManagedFiles (Join-Path $UserDir '.codex/prompts') 'ai-*.md' $CmdMark
  Remove-ManagedFiles (Join-Path $UserDir '.gemini/commands') 'ai-*.toml' 'ai-playbook-managed'
}
# Split a prompt file into (description, body without front matter)
function Split-Prompt([string]$Text) {
  $t = $Text -replace "`r`n", "`n"
  $m = [regex]::Match($t, '(?s)^---\n(.*?)\n---\n(.*)$')
  if (-not $m.Success) { return @('', $t) }
  $d = [regex]::Match($m.Groups[1].Value, '(?m)^description:\s*(.*)$').Groups[1].Value.Trim()
  return @($d, $m.Groups[2].Value)
}
function Install-Commands([string]$Tool) {
  foreach ($p in (Get-ChildItem (Join-Path $PBDir 'prompts') -Filter 'ai-*.md')) {
    $text = Read-Text $p.FullName
    switch ($Tool) {
      'claude' { Write-Text (Join-Path $ClaudeDir "commands/$($p.Name)") ($text.TrimEnd() + "`n`n$CmdMark`n") }
      'codex'  { Write-Text (Join-Path $UserDir ".codex/prompts/$($p.Name)") ($text.TrimEnd() + "`n`n$CmdMark`n") }
      'gemini' {
        $parts = Split-Prompt $text
        $desc = $parts[0].Replace('\', '\\').Replace('"', '\"')
        $body = $parts[1].Replace('$ARGUMENTS', '{{args}}').TrimEnd()
        $toml = "# ai-playbook-managed (generated by ai-engineering-playbook installer)`ndescription = `"$desc`"`nprompt = '''`n$body`n'''`n"
        Write-Text (Join-Path $UserDir (".gemini/commands/" + $p.BaseName + '.toml')) $toml
      }
    }
  }
}

# ---------- Optional: OpenSpec CLI ----------
function Install-OpenSpec {
  Write-Host "`nOpenSpec CLI (optional):" -ForegroundColor Cyan
  $node = Get-Command node -ErrorAction SilentlyContinue
  if (-not $node) { Write-Host "  skip   Node.js not found. Install Node >= 22.20, then rerun with -WithOpenSpec (see guides/OPENSPEC_CLI.md)" -ForegroundColor Yellow; return }
  $v = (& node -v).TrimStart('v').Split('.')
  if ([int]$v[0] -lt 22 -or ([int]$v[0] -eq 22 -and [int]$v[1] -lt 20)) { Write-Host "  skip   Node $((& node -v)) is too old; OpenSpec needs >= 22.20" -ForegroundColor Yellow; return }
  Write-Host "  run    npm install -g @fission-ai/openspec@latest"
  & npm install -g '@fission-ai/openspec@latest'
  if ($LASTEXITCODE -ne 0) { Write-Host "  FAIL   npm install failed (see output above)" -ForegroundColor Red; return }
  & openspec config set telemetry.enabled false *> $null
  Write-Host "  ok     openspec $((& openspec --version) 2>$null) (telemetry disabled)" -ForegroundColor Green
  Write-Host "  next   in a repo: openspec init   (then the playbook still governs; see guides/OPENSPEC_CLI.md)"
}

# =====================================================================
if ($Uninstall) {
  Write-Host "`nUninstalling AI Engineering Playbook (global)`n" -ForegroundColor Cyan
  Clear-ManagedBlock (Join-Path $ClaudeDir 'CLAUDE.md')
  Remove-ManagedCommands
  if (Test-Path (Join-Path $ClaudeDir 'settings.json')) { Update-ClaudeSettings $false }
  Clear-ManagedBlock (Join-Path $UserDir '.codex/AGENTS.md')
  Clear-ManagedBlock (Join-Path $UserDir '.gemini/GEMINI.md')
  if (Test-Path $PBDir) { Remove-Item -Recurse -Force $PBDir; Write-Host "  rm     $PBDir" -ForegroundColor Yellow }
  Write-Host "`nDone. Restart your AI sessions. Project files in your repos (docs/ai, openspec) were not touched. The OpenSpec CLI (if installed) was left in place.`n"
  return
}

Write-Host "`nInstalling AI Engineering Playbook v$((Read-Text (Join-Path $Kit 'VERSION')).Trim()) for all sessions`n" -ForegroundColor Cyan

# ---------- 1. Library (master location) ----------
if (Test-Path $PBDir) { Remove-Item -Recurse -Force $PBDir }
Write-Text (Join-Path $PBDir 'AGENTS.md') (Expand-Tokens (Read-Text (Join-Path $Kit 'core/AI_RULES.md')))
foreach ($dir in @('guides', 'checklists', 'templates', 'prompts', 'adapters/chatgpt', 'governance', 'pilot')) {
  foreach ($f in (Get-ChildItem (Join-Path $Kit $dir) -Recurse -File)) {
    $rel = $f.FullName.Substring($Kit.Length + 1)
    Write-Text (Join-Path $PBDir $rel) (Expand-Tokens (Read-Text $f.FullName))
  }
}
foreach ($f in @('PLAYBOOK.md', 'README.md', 'TEAM_QUICKSTART.md', 'VERSION')) {
  if (Test-Path (Join-Path $Kit $f)) { Copy-Item (Join-Path $Kit $f) (Join-Path $PBDir $f) }
}
Write-Host "  lib    $PBDir" -ForegroundColor Green
$agents = Read-Text (Join-Path $PBDir 'AGENTS.md')

# ---------- 2. Claude Code ----------
if ($Tools -contains 'claude') {
  Set-ManagedBlock (Join-Path $ClaudeDir 'CLAUDE.md') (Expand-Tokens (Read-Text (Join-Path $Kit 'adapters/claude/CLAUDE.global.md')))
  Remove-ManagedFiles (Join-Path $ClaudeDir 'commands') 'ai-*.md' $CmdMark
  if ($Commands -eq 'on') { Install-Commands 'claude'; Write-Host "  cmds   $ClaudeDir\commands\ai-*.md" -ForegroundColor Green }
  else { Write-Host "  OFF    commands (commands=off)" -ForegroundColor Yellow }
  # Remove the full kit list first, so a rule switched off since the last install really goes away
  if (Test-Path (Join-Path $ClaudeDir 'settings.json')) { Update-ClaudeSettings $false | Out-Null }
  if ($DenyList -eq 'on') {
    Update-ClaudeSettings $true @(Get-KitDeny | Where-Object { $Skip -notcontains $_ })
    foreach ($r in $Skip) { Write-Host "  OFF    deny rule: $r" -ForegroundColor Yellow }
  }
  else { Write-Host "  OFF    Claude deny-list (deny_list=off): the AI can read .env/keys and force-push. Record an ADR." -ForegroundColor Yellow }
}

# ---------- 3. Codex CLI ----------
$codexOn = $false; $geminiOn = $false
if ($Tools -contains 'codex') {
  if (Test-Tool 'codex' '.codex') {
    $codexOn = $true
    Set-ManagedBlock (Join-Path $UserDir '.codex/AGENTS.md') $agents
    Remove-ManagedFiles (Join-Path $UserDir '.codex/prompts') 'ai-*.md' $CmdMark
    if ($Commands -eq 'on') { Install-Commands 'codex' }
    Write-Host "  cmds   ~/.codex/prompts/ai-*.md  (use as /prompts:ai-task ...)" -ForegroundColor Green
  }
  else { Write-Host "  skip   Codex not detected (rerun after installing it)" -ForegroundColor DarkGray }
}

# ---------- 4. Gemini CLI ----------
if ($Tools -contains 'gemini') {
  if (Test-Tool 'gemini' '.gemini') {
    $geminiOn = $true
    Set-ManagedBlock (Join-Path $UserDir '.gemini/GEMINI.md') $agents
    Remove-ManagedFiles (Join-Path $UserDir '.gemini/commands') 'ai-*.toml' 'ai-playbook-managed'
    if ($Commands -eq 'on') { Install-Commands 'gemini' }
    Write-Host "  cmds   ~/.gemini/commands/ai-*.toml  (use as /ai-task ...)" -ForegroundColor Green
  }
  else { Write-Host "  skip   Gemini CLI not detected (rerun after installing it)" -ForegroundColor DarkGray }
}

if ($WithOpenSpec) { Install-OpenSpec }

# ---------- Record what is on/off (read by humans and by the AI at session start) ----------
$rec = @('# Install settings (written by the installer; do not edit; change ~/.ai-playbook.conf or flags and rerun)', '',
  "- Version: $((Read-Text (Join-Path $Kit 'VERSION')).Trim())",
  "- Installed: $((Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mmZ'))",
  "- Config file: $(if (Test-Path $Conf) { $Conf } else { 'none (defaults)' })",
  "- Tools requested: $($Tools -join ',') (Codex wired: $codexOn, Gemini wired: $geminiOn)",
  "- Slash commands: $Commands",
  "- Claude deny-list: $DenyList")
if ($DenyList -eq 'on') { foreach ($r in $Skip) { $rec += "  - rule switched OFF: $r" } }
$rec += "- OpenSpec CLI install requested: $(if ($WithOpenSpec) { 'yes' } else { 'no' })"
$rec += ''
$rec += 'Anything OFF above weakens a default. Each OFF item needs an ADR with *Risk accepted by* (guides/CONFIGURATION.md).'
Write-Text (Join-Path $PBDir 'INSTALL_SETTINGS.md') (($rec -join "`n") + "`n")
Write-Host "  rec    $PBDir\INSTALL_SETTINGS.md" -ForegroundColor Green

# ---------- Doctor ----------
Write-Host "`nChecks:" -ForegroundColor Cyan
function Show-Check([string]$Label, [bool]$Ok) {
  if ($Ok) { Write-Host "  [ok]   $Label" -ForegroundColor Green } else { Write-Host "  [FAIL] $Label" -ForegroundColor Red }
}
Show-Check 'Library present' (Test-Path (Join-Path $PBDir 'AGENTS.md'))
if ($Tools -contains 'claude') {
  Show-Check 'Claude CLAUDE.md imports playbook' ((Read-Text (Join-Path $ClaudeDir 'CLAUDE.md')).Contains('@~/.ai-playbook/AGENTS.md'))
  if ($Commands -eq 'on') { Show-Check 'Claude commands installed' ((Get-ChildItem (Join-Path $ClaudeDir 'commands') -Filter 'ai-*.md').Count -ge 10) }
  $ok = $true; try { $null = (Read-Text (Join-Path $ClaudeDir 'settings.json')) | ConvertFrom-Json } catch { $ok = $false }
  Show-Check 'Claude settings.json valid JSON' $ok
  Show-Check 'No per-prompt hook (rules load once per session)' (-not (Read-Text (Join-Path $ClaudeDir 'settings.json')).Contains($HookMark))
}
if ($codexOn) { Show-Check 'Codex AGENTS.md + prompts' (((Read-Text (Join-Path $UserDir '.codex/AGENTS.md')).Contains('ai-playbook:start')) -and ((Get-ChildItem (Join-Path $UserDir '.codex/prompts') -Filter 'ai-*.md').Count -ge 10)) }
if ($geminiOn) { Show-Check 'Gemini GEMINI.md + commands' (((Read-Text (Join-Path $UserDir '.gemini/GEMINI.md')).Contains('ai-playbook:start')) -and ((Get-ChildItem (Join-Path $UserDir '.gemini/commands') -Filter 'ai-*.toml').Count -ge 10)) }
$os = Get-Command openspec -ErrorAction SilentlyContinue
if ($os) { Write-Host "  [info] OpenSpec CLI found: playbook CLI mode available (AGENTS.md section 6)" -ForegroundColor DarkCyan }
else { Write-Host "  [info] OpenSpec CLI not installed (optional; rerun with -WithOpenSpec)" -ForegroundColor DarkGray }

Write-Host @"

Done. Next:
  1. Close running AI sessions and start new ones. Rules load at session start. (A session you must keep: run /ai-sync.)
  2. In Claude Code, /memory should list ~/.claude/CLAUDE.md (the rules load once at session start; no per-prompt hook).
  3. In each repo:  /ai-init  (first time only; creates docs/ai + openspec)  then  /ai-resume  to continue work.
     Or just type what you want; the AI interviews you first, then plans, then builds.
  4. Switching tools (limit reached)? Open the other tool in the same repo and run ai-resume. State lives in docs/ai.
  Update later: git pull in the kit folder, then rerun this script.

"@

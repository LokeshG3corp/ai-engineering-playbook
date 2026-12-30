<#
.SYNOPSIS
  OPTIONAL per-repository install: commits the playbook INTO a repo (for Cursor, Copilot, CI bots,
  chat-tool uploads, or teammates who haven't run the global install).
  Most developers only need install-global.ps1, plus /ai-init in each repo.

.EXAMPLE
  ./install/install.ps1 -Target C:\code\my-app                       # Cursor + Copilot (default)
  ./install/install.ps1 -Target C:\code\my-app -Tools cursor,copilot,claude,gemini
  ./install/install.ps1 -Target C:\code\my-app -Force                # refresh managed files
  ./install/install.ps1 -Target C:\code\my-app -WithCI               # also add the enforced CI gates
#>
param(
  [Parameter(Mandatory = $true)][string]$Target,
  [string[]]$Tools = @('cursor', 'copilot'),
  [switch]$Force,
  [switch]$WithCI                                                   # also add the enforced CI gates
)

$ErrorActionPreference = 'Stop'
# Accept both -Tools a,b and -Tools 'a,b' (install.cmd and -File pass one string)
$Tools = @($Tools | ForEach-Object { $_ -split ',' } | ForEach-Object { $_.Trim().ToLower() } | Where-Object { $_ })
$Kit = Split-Path -Parent $PSScriptRoot
$Utf8 = New-Object System.Text.UTF8Encoding $false
if (-not (Test-Path $Target -PathType Container)) { throw "Target folder not found: $Target" }
$Target = (Resolve-Path $Target).Path

function Read-Text([string]$Path) { [System.IO.File]::ReadAllText($Path) }
function Expand-Tokens([string]$Text) { $Text.Replace('{{PB}}', 'docs/ai') }
function Write-RepoFile([string]$RelPath, [string]$Content, [switch]$Managed) {
  # Managed = playbook-owned (refreshed with -Force). Unmanaged = project-owned (never overwritten).
  $dest = Join-Path $Target $RelPath
  $dir = Split-Path -Parent $dest
  if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Force $dir | Out-Null }
  if ((Test-Path $dest) -and -not ($Force -and $Managed)) { Write-Host "  skip   $RelPath (exists)" -ForegroundColor Yellow; return }
  [System.IO.File]::WriteAllText($dest, $Content, $Utf8)
  Write-Host "  write  $RelPath" -ForegroundColor Green
}
function Copy-KitFile([string]$From, [string]$To, [switch]$Managed) {
  Write-RepoFile $To (Expand-Tokens (Read-Text (Join-Path $Kit $From))) -Managed:$Managed
}

$rules = Expand-Tokens (Read-Text (Join-Path $Kit 'core/AI_RULES.md'))
Write-Host "`nInstalling AI Engineering Playbook into $Target`n" -ForegroundColor Cyan

# Rules (AGENTS.md is read natively by Codex, Cursor, Copilot agent, Windsurf, Zed, Aider...)
if ((Test-Path (Join-Path $Target 'AGENTS.md')) -and -not $Force) {
  Write-RepoFile 'AGENTS.playbook.md' $rules -Managed
  Write-Host "  NOTE   AGENTS.md exists. Merge AGENTS.playbook.md into it by hand." -ForegroundColor Magenta
} else { Write-RepoFile 'AGENTS.md' $rules -Managed }

# Project memory (project-owned; never overwritten)
Copy-KitFile 'templates/PROJECT_BRIEF.md' 'docs/ai/PROJECT_BRIEF.md'
Copy-KitFile 'templates/PROGRESS.md'      'docs/ai/PROGRESS.md'
Copy-KitFile 'templates/DECISIONS.md'     'docs/ai/DECISIONS.md'
Copy-KitFile 'templates/LEARNINGS.md'     'docs/ai/LEARNINGS.md'
Copy-KitFile 'templates/openspec/README.md' 'openspec/README.md'
Copy-KitFile 'templates/pull_request_template.md' '.github/pull_request_template.md'

# Library (managed)
Copy-KitFile 'PLAYBOOK.md' 'docs/ai/PLAYBOOK.md' -Managed
foreach ($dir in @('guides', 'checklists', 'templates', 'prompts')) {
  foreach ($f in (Get-ChildItem (Join-Path $Kit $dir) -Recurse -File)) {
    $rel = ($f.FullName.Substring($Kit.Length + 1)) -replace '\\', '/'
    Copy-KitFile $rel "docs/ai/$rel" -Managed
  }
}

# Tool adapters
if ($Tools -contains 'claude') {
  $claudePath = Join-Path $Target 'CLAUDE.md'
  if (Test-Path $claudePath) {
    $existing = Read-Text $claudePath
    if ($existing -notmatch '(?m)^@AGENTS\.md\s*$') {
      [System.IO.File]::WriteAllText($claudePath, $existing.TrimEnd() + "`n`n## Team AI rules`n@AGENTS.md`n", $Utf8)
      Write-Host "  update CLAUDE.md (appended @AGENTS.md import)" -ForegroundColor Green
    } else { Write-Host "  skip   CLAUDE.md (already imports AGENTS.md)" -ForegroundColor Yellow }
  } else { Copy-KitFile 'adapters/claude/CLAUDE.md' 'CLAUDE.md' }
  foreach ($p in (Get-ChildItem (Join-Path $Kit 'prompts') -Filter 'ai-*.md')) { Copy-KitFile "prompts/$($p.Name)" ".claude/commands/$($p.Name)" -Managed }
  if (Test-Path (Join-Path $Target '.claude/settings.json')) {
    Write-Host "  NOTE   .claude/settings.json exists. Merge 'permissions.deny' from adapters/claude/settings.json by hand." -ForegroundColor Magenta
  } else { Copy-KitFile 'adapters/claude/settings.json' '.claude/settings.json' }
}
if ($Tools -contains 'cursor') {
  Write-RepoFile '.cursor/rules/playbook.mdc' ((Expand-Tokens (Read-Text (Join-Path $Kit 'adapters/cursor/header.mdc'))) + $rules) -Managed
}
if ($Tools -contains 'copilot') { Write-RepoFile '.github/copilot-instructions.md' $rules -Managed }
if ($Tools -contains 'gemini') { Copy-KitFile 'adapters/gemini/GEMINI.md' 'GEMINI.md' }

if ($WithCI) {
  Copy-KitFile 'templates/ci/github/workflows/ai-playbook-gates.yml' '.github/workflows/ai-playbook-gates.yml'   # not managed: -Force never overwrites a repo's adapted quality job
  Copy-KitFile 'templates/ci/github/dependabot.yml' '.github/dependabot.yml'
  Copy-KitFile 'templates/ci/gitleaks.toml' '.gitleaks.toml'
  Write-Host '  NOTE   CI gates added. Adapt the quality job (or run ai-enforce), then set branch protection: docs/ai/guides/ENFORCEMENT.md section 3' -ForegroundColor Magenta
}

Write-Host "`nDone. Commit:  git add AGENTS.md docs/ai openspec .github .cursor .claude .gitleaks.toml CLAUDE.md GEMINI.md`n"

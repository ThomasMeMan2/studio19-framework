# new-studio19-project.ps1
# Studio 19 project bootstrap script
# 
# Usage:
#   .\new-studio19-project.ps1 -Name "harbour-funding-portal" -Client "The Harbour" -Level 1 -Description "Investor campaign portal"
#   Optioneel: -Stack python of -Stack node zet .github\workflows\ci.yml klaar.

param(
    [Parameter(Mandatory=$true)]
    [string]$Name,
    
    [Parameter(Mandatory=$false)]
    [string]$Client = "",
    
    [Parameter(Mandatory=$false)]
    [ValidateSet("0", "1", "2")]
    [string]$Level = "1",
    
    [Parameter(Mandatory=$false)]
    [string]$Description = "",
    
    [Parameter(Mandatory=$false)]
    [string]$BasePath = "C:\Users\thoma\Projects\Claude Code",

    # CI-sjabloon uit $HOME\ai-os\patronen\ci\: python of node. Leeg = overslaan.
    [Parameter(Mandatory=$false)]
    [ValidateSet("python", "node")]
    [string]$Stack = ""
)

# Geen "Stop" - git native commands schrijven warnings naar stderr
# die anders als errors worden behandeld
$ErrorActionPreference = "Continue"

# 1. Project folder
$projectPath = Join-Path $BasePath $Name
if (Test-Path $projectPath) {
    Write-Host "Folder bestaat al: $projectPath" -ForegroundColor Red
    Write-Host "Verwijder eerst met: Remove-Item -Path '$projectPath' -Recurse -Force" -ForegroundColor Yellow
    exit 1
}

Write-Host "-> Project folder aanmaken: $projectPath" -ForegroundColor Cyan
New-Item -Path $projectPath -ItemType Directory -Force | Out-Null
Set-Location $projectPath

# 2. Git init + config (suppress warnings)
Write-Host "-> Git initialiseren" -ForegroundColor Cyan
git init -q 2>&1 | Out-Null
git config core.autocrlf true
git config core.safecrlf false

# 3. Folder structuur op basis van level
New-Item -Path "docs" -ItemType Directory -Force | Out-Null

if ($Level -eq "0") {
    $readmeContent = @"
# $Name

Quick automation. No PRD required.

## What this does
$Description
"@
    $readmeContent | Set-Content -Path "README.md" -Encoding utf8
}

if ($Level -ge "1") {
    $today = Get-Date -Format "yyyy-MM-dd"
    $prdContent = @"
# PRD: $Name

> **Linked Notion Use Case:** _TBD_
> **Status:** Draft
> **Last updated:** $today
> **Klant:** $Client
> **Contractor:** Studio 19 / Mineshaft BV (Thomas Meersseman)

## 1. Goal
$Description

_Vul aan via de use-case-to-prd skill in Claude Code, of handmatig._

## 2. Scope
**In scope:**
- TBD

**Out of scope:**
- TBD

## 3. Trigger & flow
TBD

## 4. Functional requirements
1. [MUST] TBD

## 5. Technical requirements
- **Stack:** TBD
- **Integraties:** TBD
- **Deployment:** TBD

## 6. Acceptance criteria
- [ ] TBD

## 7. Architectural notes
TBD

## 8. Open questions
- [ ] TBD

## 9. References
- Notion use case: TBD
"@
    $prdContent | Set-Content -Path "docs\prd.md" -Encoding utf8
}

if ($Level -eq "2") {
    "# Tech Spec: $Name`n`nTBD" | Set-Content -Path "docs\tech-spec.md" -Encoding utf8
    "# Architecture: $Name`n`n## Decisions Log`n`nTBD" | Set-Content -Path "docs\architecture.md" -Encoding utf8
}

# 4. .gitignore
$gitignoreContent = @"
# Dependencies
node_modules/
__pycache__/
*.pyc

# Environment / secrets
.env
.env.local
*.env

# OS files
.DS_Store
Thumbs.db
desktop.ini

# Logs
*.log
logs/

# Build output
dist/
build/
.next/
out/

# IDE
.vscode/
.idea/

# Python venv
venv/
.venv/

# Claude Code internals
.claude/
"@
$gitignoreContent | Set-Content -Path ".gitignore" -Encoding utf8

# 5. CLAUDE.md voor project
$claudeMdContent = @"
# $Name

## Context
Klant: $Client
Doel: $Description
Level: $Level (Studio 19 sizing)
Source of truth: docs/prd.md

## Stack (vul aan tijdens build)
- TBD

## Key files
- docs/prd.md (single source of truth voor scope)
"@

if ($Level -eq "2") {
    $claudeMdContent += "`n- docs/tech-spec.md (technische uitwerking)"
    $claudeMdContent += "`n- docs/architecture.md (systeemontwerp + decisions log)"
}

$claudeMdContent += @"


## Known quirks
- (vul aan wanneer je tegen iets aanloopt)

## Open items
Zie section 8 van docs/prd.md
"@

$claudeMdContent | Set-Content -Path "CLAUDE.md" -Encoding utf8

# 5b. CI-sjabloon (python of node), anders overslaan met een melding
$ciStack = $Stack
if (-not $ciStack) {
    if ((Test-Path "pyproject.toml") -or (Test-Path "requirements.txt")) { $ciStack = "python" }
    elseif (Test-Path "package.json") { $ciStack = "node" }
}
if ($ciStack) {
    $ciTemplate = Join-Path $HOME "ai-os\patronen\ci\$ciStack.yml"
    if (Test-Path $ciTemplate) {
        Write-Host "-> CI-sjabloon ($ciStack) naar .github\workflows\ci.yml" -ForegroundColor Cyan
        New-Item -Path ".github\workflows" -ItemType Directory -Force | Out-Null
        Copy-Item -Path $ciTemplate -Destination ".github\workflows\ci.yml"
    } else {
        Write-Host "CI-sjabloon niet gevonden: $ciTemplate. CI overgeslagen." -ForegroundColor Yellow
    }
} else {
    Write-Host "Geen stack bekend (geen -Stack, pyproject.toml, requirements.txt of package.json): CI overgeslagen." -ForegroundColor Yellow
    Write-Host "   Later toevoegen: kopieer een sjabloon uit $HOME\ai-os\patronen\ci\ naar .github\workflows\ci.yml" -ForegroundColor Yellow
}

# 6. Eerste commit (warnings naar null, exit code check)
Write-Host "-> Initial commit" -ForegroundColor Cyan
git add . 2>&1 | Out-Null
if ($LASTEXITCODE -ne 0) {
    Write-Host "git add faalde" -ForegroundColor Red
    exit 1
}
git commit -m "chore: initial Studio 19 project setup (level $Level)" -q 2>&1 | Out-Null
if ($LASTEXITCODE -ne 0) {
    Write-Host "git commit faalde" -ForegroundColor Red
    exit 1
}

# 7. GitHub repo aanmaken + pushen
Write-Host "-> GitHub repo aanmaken" -ForegroundColor Cyan
gh repo create $Name --private --source=. --remote=origin --push
if ($LASTEXITCODE -ne 0) {
    Write-Host "gh repo create faalde" -ForegroundColor Red
    exit 1
}

# 8. VSCode openen
Write-Host "-> VSCode openen" -ForegroundColor Cyan
code .

Write-Host ""
Write-Host "Project klaar: $projectPath" -ForegroundColor Green
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Yellow
Write-Host "  1. In VSCode terminal: claude"
Write-Host "  2. In Claude Code: Genereer PRD vanuit Notion use case <URL>"
Write-Host "     (of vul docs/prd.md handmatig in voor Level 0)"
Write-Host ""

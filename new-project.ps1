# Studio 19 — New Project Setup Script (PowerShell)
# Fetches templates from GitHub and creates a new project locally
#
# Usage: .\new-project.ps1 <project-name> <level>
# Level: 0 = quick automation / n8n workflow
#        1 = client tool / small app
#        2 = full application
#
# Example: .\new-project.ps1 harbour-data-enricher 0

param(
    [Parameter(Mandatory=$true)]
    [string]$ProjectName,

    [Parameter(Mandatory=$false)]
    [int]$Level = 0
)

# ── Config ────────────────────────────────────────────────────────────────────
$GithubUser = "ThomasMeMan2"
$FrameworkRepo = "studio19-framework"
$GithubRaw = "https://raw.githubusercontent.com/$GithubUser/$FrameworkRepo/main"
$TargetDir = Join-Path (Get-Location) $ProjectName

# ── Colors ────────────────────────────────────────────────────────────────────
function Write-Green  { param($msg) Write-Host "✓ $msg" -ForegroundColor Green }
function Write-Blue   { param($msg) Write-Host $msg -ForegroundColor Cyan }
function Write-Yellow { param($msg) Write-Host $msg -ForegroundColor Yellow }
function Write-Red    { param($msg) Write-Host "✗ $msg" -ForegroundColor Red }

# ── Helper ────────────────────────────────────────────────────────────────────
function Fetch-File {
    param($RemotePath, $LocalPath)
    $dir = Split-Path $LocalPath -Parent
    if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    try {
        Invoke-WebRequest -Uri "$GithubRaw/$RemotePath" -OutFile $LocalPath -UseBasicParsing
        # Replace [Project Name] placeholder
        (Get-Content $LocalPath -Raw) -replace '\[Project Name\]', $ProjectName | Set-Content $LocalPath -NoNewline
    } catch {
        Write-Red "Failed to fetch: $RemotePath"
        exit 1
    }
}

# ── Start ─────────────────────────────────────────────────────────────────────
Write-Blue "Studio 19 — Creating project: $ProjectName (Level $Level)"
Write-Host ""

if (Test-Path $TargetDir) {
    Write-Red "Directory '$ProjectName' already exists."
    exit 1
}

# Create folder structure
@("docs", "workflows", "tools", ".tmp") | ForEach-Object {
    New-Item -ItemType Directory -Path (Join-Path $TargetDir $_) -Force | Out-Null
}

# ── Fetch from GitHub ─────────────────────────────────────────────────────────
Fetch-File "CLAUDE.md" "$TargetDir\CLAUDE.md"
Write-Green "CLAUDE.md"

Fetch-File "templates/tech-spec.md" "$TargetDir\docs\tech-spec.md"
Write-Green "docs/tech-spec.md"

if ($Level -ge 1) {
    Fetch-File "templates/architecture.md" "$TargetDir\docs\architecture.md"
    Write-Green "docs/architecture.md"
}

if ($Level -ge 2) {
    Fetch-File "templates/product-brief.md" "$TargetDir\docs\product-brief.md"
    Write-Green "docs/product-brief.md"
}

Fetch-File "templates/workflow.md" "$TargetDir\workflows\example-workflow.md"
Write-Green "workflows/example-workflow.md"

# ── Create local files ────────────────────────────────────────────────────────
@"
# Copy this file to .env and fill in your values
# NEVER commit .env to git

ANTHROPIC_API_KEY=
N8N_API_KEY=
N8N_BASE_URL=http://localhost:5678

# Add project-specific keys below
"@ | Set-Content "$TargetDir\.env.example"

Copy-Item "$TargetDir\.env.example" "$TargetDir\.env"
Write-Green ".env + .env.example"

@"
.env
.tmp/
__pycache__/
*.pyc
.DS_Store
node_modules/
credentials.json
token.json
"@ | Set-Content "$TargetDir\.gitignore"
Write-Green ".gitignore"

$checklist = "- [ ] ``docs/tech-spec.md`` — define requirements before building"
if ($Level -ge 2) { $checklist = "- [ ] ``docs/product-brief.md`` — complete before tech spec`n$checklist" }
if ($Level -ge 1) { $checklist += "`n- [ ] ``docs/architecture.md`` — define system design before coding" }

@"
# $ProjectName

> Studio 19 project — Level $Level

## Quick Start

``````
cp .env.example .env
# Fill in .env with your API keys
``````

## Checklist

$checklist
- [ ] ``workflows/`` — add workflow MDs for each task type
- [ ] ``tools/`` — add Python scripts for deterministic execution

## Structure

``````
docs/         # Specs and architecture (source of truth)
workflows/    # Markdown SOPs
tools/        # Python scripts
.tmp/         # Temporary files (disposable)
``````
"@ | Set-Content "$TargetDir\README.md"
Write-Green "README.md"

# ── Done ──────────────────────────────────────────────────────────────────────
Write-Host ""
Write-Blue "Project ready at: $TargetDir"
Write-Host ""
Write-Yellow "Next steps:"

if ($Level -ge 2) {
    Write-Host "  1. Open $ProjectName/ in Claude Code"
    Write-Host "  2. Set Plan Mode ON"
    Write-Host "  3. Say: 'Read CLAUDE.md, then help me complete docs/product-brief.md for: [describe your idea]'"
    Write-Host "  4. product-brief -> tech-spec -> architecture -> build"
} elseif ($Level -eq 1) {
    Write-Host "  1. Open $ProjectName/ in Claude Code"
    Write-Host "  2. Set Plan Mode ON"
    Write-Host "  3. Say: 'Read CLAUDE.md, then help me complete docs/tech-spec.md for: [describe your idea]'"
    Write-Host "  4. tech-spec -> architecture -> build"
} else {
    Write-Host "  1. Open $ProjectName/ in Claude Code"
    Write-Host "  2. Set Plan Mode ON"
    Write-Host "  3. Say: 'Read CLAUDE.md, then help me complete docs/tech-spec.md for: [describe your idea]'"
    Write-Host "  4. tech-spec -> build"
}

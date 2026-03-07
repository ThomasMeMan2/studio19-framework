# Studio 19 - New Project Setup Script (PowerShell)
# Fetches templates from GitHub and creates a new project locally
#
# Usage: & "path\to\new-project.ps1" <project-name> <level>
# Level: 0 = quick automation / n8n workflow
#        1 = client tool / small app
#        2 = full application
#
# Example: & "C:\Users\thoma\studio19-framework\new-project.ps1" harbour-data-enricher 0

param(
    [Parameter(Mandatory=$true)]
    [string]$ProjectName,

    [Parameter(Mandatory=$false)]
    [int]$Level = 0
)

# Config
$GithubUser = "ThomasMeMan2"
$FrameworkRepo = "studio19-framework"
$GithubRaw = "https://raw.githubusercontent.com/$GithubUser/$FrameworkRepo/main"
$TargetDir = Join-Path (Get-Location) $ProjectName
$GlobalEnvFile = Join-Path $env:USERPROFILE ".studio19\.env"

# Helpers
function Write-Green  { param($msg) Write-Host "OK $msg" -ForegroundColor Green }
function Write-Blue   { param($msg) Write-Host $msg -ForegroundColor Cyan }
function Write-Yellow { param($msg) Write-Host $msg -ForegroundColor Yellow }
function Write-Red    { param($msg) Write-Host "ERROR: $msg" -ForegroundColor Red }

# Load global env file and return value for a key
function Get-EnvValue {
    param($Key)
    if (Test-Path $GlobalEnvFile) {
        $line = Get-Content $GlobalEnvFile | Where-Object { $_ -match "^$Key=" }
        if ($line) { return $line.Split('=', 2)[1] }
    }
    return $null
}

function Fetch-File {
    param($RemotePath, $LocalPath)
    $dir = Split-Path $LocalPath -Parent
    if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    
    $token = Get-EnvValue "GITHUB_TOKEN"
    $headers = @{}
    if ($token) { $headers["Authorization"] = "token $token" }
    
    try {
        Invoke-WebRequest -Uri "$GithubRaw/$RemotePath" -OutFile $LocalPath -UseBasicParsing -Headers $headers
        $content = Get-Content $LocalPath -Raw
        $content = $content -replace '\[Project Name\]', $ProjectName
        Set-Content -Path $LocalPath -Value $content -NoNewline
    } catch {
        Write-Red "Failed to fetch: $RemotePath ($_)"
        exit 1
    }
}

# Start
Write-Blue "Studio 19 - Creating project: $ProjectName (Level $Level)"
Write-Host ""

if (Test-Path $TargetDir) {
    Write-Red "Directory '$ProjectName' already exists."
    exit 1
}

# Create folder structure
foreach ($folder in @("docs", "workflows", "tools", ".tmp")) {
    New-Item -ItemType Directory -Path (Join-Path $TargetDir $folder) -Force | Out-Null
}

# Fetch from GitHub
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

# Create .env.example (always empty/placeholder)
$envExample = @"
# Copy this file to .env and fill in your values
# NEVER commit .env to git

ANTHROPIC_API_KEY=
N8N_API_KEY=
N8N_BASE_URL=

# Add project-specific keys below
"@
Set-Content "$TargetDir\.env.example" $envExample
Write-Green ".env.example"

# Create .env - load from global ~/.studio19/.env if it exists
if (Test-Path $GlobalEnvFile) {
    Copy-Item $GlobalEnvFile "$TargetDir\.env"
    Write-Green ".env (loaded from ~/.studio19/.env)"
} else {
    Copy-Item "$TargetDir\.env.example" "$TargetDir\.env"
    Write-Yellow ".env created (empty - no ~/.studio19/.env found)"
}

# Create .gitignore
$gitignore = @"
.env
.tmp/
__pycache__/
*.pyc
.DS_Store
node_modules/
credentials.json
token.json
"@
Set-Content "$TargetDir\.gitignore" $gitignore
Write-Green ".gitignore"

# Create README
$readme = "# $ProjectName`n`n> Studio 19 project - Level $Level`n`n## Checklist`n`n"
if ($Level -ge 2) { $readme += "- [ ] docs/product-brief.md`n" }
$readme += "- [ ] docs/tech-spec.md`n"
if ($Level -ge 1) { $readme += "- [ ] docs/architecture.md`n" }
$readme += "- [ ] workflows/`n- [ ] tools/`n"
Set-Content "$TargetDir\README.md" $readme
Write-Green "README.md"

# Done
Write-Host ""
Write-Blue "Project ready at: $TargetDir"
Write-Host ""
Write-Yellow "Next steps:"
Write-Host "  1. Open $ProjectName/ in Claude Code"
Write-Host "  2. Set Plan Mode ON"

if ($Level -ge 2) {
    Write-Host "  3. Say: 'Read CLAUDE.md, then help me complete docs/product-brief.md for: [your idea]'"
    Write-Host "  4. product-brief -> tech-spec -> architecture -> build"
} elseif ($Level -eq 1) {
    Write-Host "  3. Say: 'Read CLAUDE.md, then help me complete docs/tech-spec.md for: [your idea]'"
    Write-Host "  4. tech-spec -> architecture -> build"
} else {
    Write-Host "  3. Say: 'Read CLAUDE.md, then help me complete docs/tech-spec.md for: [your idea]'"
    Write-Host "  4. tech-spec -> build"
}

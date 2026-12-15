<#
.SYNOPSIS
  PS-035 - Safely upload a local project folder to GitHub.

.DESCRIPTION
  1. Checks that git is installed and the folder exists
  2. Scans for secrets (keys, tokens, .env files) and oversized files
  3. Creates a .gitignore if missing
  4. Initializes git, commits, and pushes to GitHub

  Works on Windows PowerShell 5.1 and PowerShell 7.

.PARAMETER ProjectPath
  Folder to upload.

.PARAMETER RemoteUrl
  Existing empty GitHub repo URL (https://github.com/USER/REPO.git).

.PARAMETER RepoName
  New repo name. Requires GitHub CLI (gh) and "gh auth login".

.PARAMETER Private
  With -RepoName: create the repo as private.

.PARAMETER DryRun
  Run all checks and show what would happen. Changes nothing.

.PARAMETER Force
  Continue even if the secret scan finds something (not recommended).

.EXAMPLE
  .\PS-035-GitHub-Upload.ps1 -ProjectPath "G:\05_Pydantic_AI" -RepoName "pydantic-ai" -Private -DryRun

.EXAMPLE
  .\PS-035-GitHub-Upload.ps1 -ProjectPath "G:\proj" -RemoteUrl "https://github.com/USER/REPO.git"
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)][string]$ProjectPath,
    [string]$RemoteUrl,
    [string]$RepoName,
    [switch]$Private,
    [string]$Branch = "main",
    [string]$Message = "Initial commit",
    [switch]$DryRun,
    [switch]$Force
)

$ErrorActionPreference = "Stop"

function Info($m) { Write-Host "[INFO]  $m" -ForegroundColor Cyan }
function Ok($m)   { Write-Host "[ OK ]  $m" -ForegroundColor Green }
function Warn($m) { Write-Host "[WARN]  $m" -ForegroundColor Yellow }
function Fail($m) { Write-Host "[FAIL]  $m" -ForegroundColor Red; exit 1 }

function Invoke-Git {
    param([Parameter(ValueFromRemainingArguments = $true)][string[]]$GitArgs)
    & git @GitArgs
    if ($LASTEXITCODE -ne 0) { Fail "git $($GitArgs -join ' ') failed (exit $LASTEXITCODE)" }
}

# ---------- 1. Preconditions ----------
if (-not (Test-Path -LiteralPath $ProjectPath -PathType Container)) { Fail "Folder not found: $ProjectPath" }
$ProjectPath = (Resolve-Path -LiteralPath $ProjectPath).Path
if (-not (Get-Command git -ErrorAction SilentlyContinue)) { Fail "git is not installed or not on PATH. Install: winget install Git.Git" }
if (-not $RemoteUrl -and -not $RepoName) { Fail "Provide -RemoteUrl (existing repo) or -RepoName (create via gh)." }
if ($RepoName -and -not (Get-Command gh -ErrorAction SilentlyContinue)) { Fail "-RepoName needs GitHub CLI. Install: winget install GitHub.cli ; then: gh auth login" }

Info "Project : $ProjectPath"
Info "Branch  : $Branch"
if ($DryRun) { Warn "DRY RUN - nothing will be changed." }

# ---------- 2. Secret and size scan ----------
$skipDirs   = '\\(\.git|node_modules|\.venv|venv|__pycache__|dist|build)(\\|$)'
$binaryExt  = '\.(png|jpg|jpeg|gif|webp|ico|pdf|zip|7z|rar|gz|exe|dll|bin|mp3|mp4|mov|woff2?|ttf|otf|pyc)$'
$badNames   = '(^|\\)(\.env(\..+)?|id_rsa.*|id_ed25519.*|.*\.pem|.*\.pfx|.*\.p12|.*\.key|credentials.*\.json|secrets?\.(json|ya?ml))$'
$patterns = @{
    "GitHub token"        = 'gh[pousr]_[A-Za-z0-9]{36,}'
    "GitHub fine-grained" = 'github_pat_[A-Za-z0-9_]{50,}'
    "AWS access key"      = 'AKIA[0-9A-Z]{16}'
    "Private key block"   = '-----BEGIN [A-Z ]*PRIVATE KEY-----'
    "API key (sk-...)"    = '\bsk-[A-Za-z0-9_-]{20,}'
    "Slack token"         = 'xox[baprs]-[A-Za-z0-9-]{10,}'
    "Google API key"      = 'AIza[0-9A-Za-z_-]{35}'
}

Info "Scanning files..."
$files = Get-ChildItem -LiteralPath $ProjectPath -Recurse -File -Force -ErrorAction SilentlyContinue |
         Where-Object { $_.FullName -notmatch $skipDirs }

$findings = New-Object System.Collections.ArrayList
$tooBig   = New-Object System.Collections.ArrayList

foreach ($f in $files) {
    $rel = $f.FullName.Substring($ProjectPath.Length).TrimStart('\')
    if ($f.Length -gt 100MB) { [void]$tooBig.Add("$rel ($([math]::Round($f.Length/1MB)) MB)"); continue }
    if ($f.Length -gt 50MB)  { Warn "Large file (>50 MB): $rel" }
    if ($rel -match $badNames) { [void]$findings.Add("Sensitive file name: $rel"); continue }
    if ($f.Name -match $binaryExt -or $f.Length -gt 2MB) { continue }
    try { $text = [System.IO.File]::ReadAllText($f.FullName) } catch { continue }
    foreach ($k in $patterns.Keys) {
        if ($text -match $patterns[$k]) { [void]$findings.Add("$k pattern in: $rel") }
    }
}

if ($tooBig.Count -gt 0) {
    $tooBig | ForEach-Object { Write-Host "  - $_" -ForegroundColor Red }
    Fail "Files over 100 MB cannot be pushed to GitHub. Remove them or use Git LFS."
}
if ($findings.Count -gt 0) {
    Warn "Possible secrets found (values are not printed):"
    $findings | ForEach-Object { Write-Host "  - $_" -ForegroundColor Yellow }
    if (-not $Force) { Fail "Aborted. Remove or ignore these files, rotate any exposed keys, or re-run with -Force." }
    Warn "-Force given: continuing despite findings."
} else {
    Ok "No secrets or oversized files detected ($($files.Count) files scanned)."
}

if ($DryRun) {
    Ok "Dry run complete. Re-run without -DryRun to upload."
    exit 0
}

# ---------- 3. .gitignore ----------
Set-Location -LiteralPath $ProjectPath
$gi = Join-Path $ProjectPath ".gitignore"
if (-not (Test-Path -LiteralPath $gi)) {
    $lines = @(
        "# Created by PS-035",
        ".env", ".env.*", "*.pem", "*.key", "*.pfx",
        "node_modules/", ".venv/", "venv/", "__pycache__/", "*.pyc",
        "dist/", "build/", "*.log", ".DS_Store", "Thumbs.db"
    )
    Set-Content -LiteralPath $gi -Value $lines -Encoding ASCII
    Ok "Created .gitignore"
}

# ---------- 4. Git init and commit ----------
if (-not (Test-Path -LiteralPath (Join-Path $ProjectPath ".git"))) {
    Invoke-Git init
    Ok "Initialized git repository"
}
Invoke-Git checkout -B $Branch
Invoke-Git add -A

$pending = & git status --porcelain
if ($pending) {
    Invoke-Git commit -m $Message
    Ok "Committed changes"
} else {
    Info "Nothing new to commit."
}

# ---------- 5. Push ----------
if ($RepoName) {
    $vis = "--public"
    if ($Private) { $vis = "--private" }
    Info "Creating GitHub repo '$RepoName' ($vis) and pushing..."
    & gh repo create $RepoName $vis --source . --remote origin --push
    if ($LASTEXITCODE -ne 0) { Fail "gh repo create failed. Run 'gh auth status' to check login." }
} else {
    $existing = & git remote
    if ($existing -contains "origin") { Invoke-Git remote set-url origin $RemoteUrl }
    else { Invoke-Git remote add origin $RemoteUrl }
    Invoke-Git push -u origin $Branch
}

Ok "Upload finished."

<#
init-and-push.ps1

Interactive helper to initialize git (if not already), create an initial commit, add a remote and push.

USAGE:
  Run from repo root in PowerShell. The script will prompt you for the remote URL (e.g. git@github.com:youruser/repo.git)
  It will not alter your SSH keys; you should have your key loaded in the agent or configured in Windows as you prefer.

Notes:
- This script will run `git init` only if the repo is not already a git repo.
- It will create a commit with current workspace changes (you may want to review `git status` first).
- Pushing requires your credentials/SSH key to be configured in your environment.
#>

param()

function Run($cmd){ Write-Host "\n> $cmd" -ForegroundColor Cyan; iex $cmd }

# Ensure we run from repo root
$repoRoot = Split-Path -Parent $MyInvocation.MyCommand.Definition
Set-Location $repoRoot

# Check git availability
if (-not (Get-Command git -ErrorAction SilentlyContinue)){
    Write-Host "git is not available on PATH. Please install git first." -ForegroundColor Red
    exit 1
}

# Show status and confirm
Run 'git status --porcelain --untracked-files=normal'
$proceed = Read-Host "Proceed to initialize/commit/push this repository? (y/N)"
if ($proceed -notmatch '^(y|Y)') { Write-Host 'Aborted.'; exit 0 }

# Init if needed
if (-not (Test-Path .git)){
    Run 'git init'
}

# Add files
Run 'git add -A'
Run 'git commit -m "Initial commit: portable VSCode STM32 setup"'

# Remote
$remote = Read-Host "Enter remote URL (SSH or HTTPS). Leave empty to skip pushing"
if ($remote -and $remote.Length -gt 0){
    # Add remote if not exists
    $exists = git remote
    if ($exists -notmatch 'origin'){
        Run "git remote add origin $remote"
    }
    $branch = Read-Host "Enter branch to push (default: main)"
    if (-not $branch) { $branch = 'main' }
    Run "git branch -M $branch"
    Run "git push -u origin $branch"
    Write-Host 'Push complete (if credentials were accepted).' -ForegroundColor Green
} else {
    Write-Host 'Remote not provided. Local commit created.' -ForegroundColor Yellow
}

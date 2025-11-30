<#
setup-user.ps1

Portable, non-admin setup script for this workspace.
- Creates `tools\gcc-arm` and `tools\make` under the workspace if missing
- Optionally downloads GNU Arm Embedded Toolchain and a standalone make binary
- Extracts archives into `tools` and normalizes folder names
- Does NOT require admin privileges

Usage (PowerShell, run from repo root):
  .\scripts\setup-user.ps1

The script will prompt before downloading any large files.
#>

param(
    [switch] $DownloadDefaults
)

function Write-Info([string]$m){ Write-Host "[INFO] $m" -ForegroundColor Cyan }
function Write-Warn([string]$m){ Write-Host "[WARN] $m" -ForegroundColor Yellow }
function Write-ErrorAndExit([string]$m){ Write-Host "[ERROR] $m" -ForegroundColor Red; exit 1 }

$repoRoot = Split-Path -Parent $MyInvocation.MyCommand.Definition
Set-Location $repoRoot
$toolsDir = Join-Path $repoRoot 'tools'
$gccDir = Join-Path $toolsDir 'gcc-arm'
$makeDir = Join-Path $toolsDir 'make'

# Default URLs (you can change these if you prefer another version)
$gccUrl = 'https://developer.arm.com/-/media/Files/downloads/gnu-rm/10.3-2021.10/gcc-arm-none-eabi-10.3-2021.10-win32.zip'
$makeUrl = 'https://sourceforge.net/projects/ezwinports/files/make/4.3-1/make-4.3-without-guile-w32-bin.zip/download'

if (-not (Test-Path $toolsDir)) { New-Item -ItemType Directory -Path $toolsDir | Out-Null }

# Helper to download and extract a zip
function Download-And-Extract($url, $destFolder, $renameTo = $null){
    $tempZip = Join-Path $env:TEMP ([IO.Path]::GetRandomFileName() + '.zip')
    Write-Info "Downloading $url"
    try{
        Invoke-WebRequest -Uri $url -OutFile $tempZip -UseBasicParsing -ErrorAction Stop
    } catch {
        Write-Warn "Download failed: $($_.Exception.Message)"
        return $false
    }
    Write-Info "Extracting to $destFolder"
    try{
        Expand-Archive -Path $tempZip -DestinationPath $destFolder -Force
    } catch {
        Write-Warn "Extraction failed: $($_.Exception.Message)"
        return $false
    }
    Remove-Item $tempZip -Force -ErrorAction SilentlyContinue

    if ($renameTo){
        # Find the first extracted child folder and rename it to $renameTo
        $child = Get-ChildItem -Path $destFolder | Where-Object { $_.PSIsContainer } | Select-Object -First 1
        if ($null -ne $child){
            $target = Join-Path $destFolder $renameTo
            if (-not (Test-Path $target)){
                Rename-Item -Path $child.FullName -NewName $renameTo -ErrorAction SilentlyContinue
            }
        }
    }
    return $true
}

# Ensure gcc toolchain
if (-not (Test-Path (Join-Path $gccDir 'bin'))){
    Write-Info "GNU Arm toolchain not found in $gccDir"
    if (-not $DownloadDefaults){
        $ans = Read-Host "Download and install the GNU Arm toolchain into '$gccDir'? (Y/n)"
        if ($ans -match '^(n|N)'){
            Write-Warn "Skipping toolchain download. Please place a toolchain under '$gccDir' with a 'bin' folder."
            goto MakeStep
        }
    }
    # Download to tools and rename the extracted folder to 'gcc-arm'
    $ok = Download-And-Extract -url $gccUrl -destFolder $toolsDir -renameTo 'gcc-arm'
    if (-not $ok){ Write-Warn "Failed to download/extract GNU Arm toolchain. Please download manually and extract to $gccDir" }
} else {
    Write-Info "GNU Arm toolchain already present at $gccDir"
}

:MakeStep
# Ensure make
if (-not (Test-Path (Join-Path $makeDir 'bin'))){
    Write-Info "make not found in $makeDir"
    if (-not $DownloadDefaults){
        $ans = Read-Host "Download and install a prebuilt make into '$makeDir'? (Y/n)"
        if ($ans -match '^(n|N)'){
            Write-Warn "Skipping make download. Please place a make binary into '$makeDir\\bin' and ensure 'make.exe' exists."
            goto FinalSteps
        }
    }
    $ok = Download-And-Extract -url $makeUrl -destFolder $toolsDir -renameTo 'make'
    if (-not $ok){ Write-Warn "Failed to download/extract make. Please download manually and extract to $makeDir" }
} else {
    Write-Info "make already present at $makeDir"
}

:FinalSteps
# Report status
Write-Info "Contents of tools folder:"
Get-ChildItem -Path $toolsDir -Depth 1 | ForEach-Object { Write-Host " - $($_.Name)" }

# Quick validations
$gccBin = Get-ChildItem -Path (Join-Path $gccDir 'bin') -Filter 'arm-none-eabi-gcc.exe' -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1
$makeExe = Get-ChildItem -Path (Join-Path $makeDir 'bin') -Filter 'make.exe' -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1

if ($null -eq $gccBin){ Write-Warn "Toolchain not detected: 'arm-none-eabi-gcc.exe' not found under $gccDir\bin" } else { Write-Info "Found toolchain: $($gccBin.FullName)" }
if ($null -eq $makeExe){ Write-Warn "make not detected: 'make.exe' not found under $makeDir\bin" } else { Write-Info "Found make: $($makeExe.FullName)" }

Write-Info "Next steps (no admin required):"
Write-Host " - Open a NEW VS Code window for the workspace so PATH changes apply." -ForegroundColor Green
Write-Host " - In VS Code: Run Task -> Build (Makefile) or run (from repo root):" -ForegroundColor Green
Write-Host "    cd Debug; ..\\tools\\make\\bin\\make.exe all" -ForegroundColor Yellow
Write-Host " - To debug: install the 'cortex-debug' extension in VS Code and attach ST-Link (requires ST-Link drivers installed on the machine)." -ForegroundColor Green

Write-Info "Setup script finished. If you want, commit the tools folder to a private artifact repo or share the tools zip to others."

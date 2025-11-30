<#
validate-tools.ps1

Checks that required tool binaries exist either in the workspace-local `tools/` folder
or on the system PATH. Prints actionable hints if something is missing.

Usage:
  From repo root:
    .\scripts\validate-tools.ps1
#>

$repoRoot = Split-Path -Parent $MyInvocation.MyCommand.Definition
Set-Location $repoRoot

$checks = @(
    @{Name='arm-none-eabi-gcc'; Local='tools\gcc-arm\bin\arm-none-eabi-gcc.exe'; Sys='arm-none-eabi-gcc'},
    @{Name='arm-none-eabi-gdb'; Local='tools\gcc-arm\bin\arm-none-eabi-gdb.exe'; Sys='arm-none-eabi-gdb'},
    @{Name='arm-none-eabi-objdump'; Local='tools\gcc-arm\bin\arm-none-eabi-objdump.exe'; Sys='arm-none-eabi-objdump'},
    @{Name='arm-none-eabi-size'; Local='tools\gcc-arm\bin\arm-none-eabi-size.exe'; Sys='arm-none-eabi-size'},
    @{Name='make'; Local='tools\make\bin\make.exe'; Sys='make'}
)

$allOk = $true
foreach ($c in $checks) {
    $localPath = Join-Path $repoRoot $c.Local
    $existsLocal = Test-Path $localPath
    $existsSys = (Get-Command $c.Sys -ErrorAction SilentlyContinue) -ne $null

    if ($existsLocal) {
        Write-Host "[OK] $($c.Name) found locally at $localPath" -ForegroundColor Green
    } elseif ($existsSys) {
        $cmd = (Get-Command $c.Sys -ErrorAction SilentlyContinue)
        Write-Host "[OK] $($c.Name) found on PATH: $($cmd.Path)" -ForegroundColor Green
    } else {
        Write-Host "[MISSING] $($c.Name) not found. Place it at: $localPath  OR install it system-wide so it's on PATH." -ForegroundColor Yellow
        $allOk = $false
    }
}

if ($allOk) {
    Write-Host "\nAll required tools are present." -ForegroundColor Cyan
    Write-Host "You can build using: cd Debug; ..\\tools\\make\\bin\\make.exe all  (or the VS Code Build task)" -ForegroundColor Cyan
    exit 0
} else {
    Write-Host "\nOne or more tools are missing. See instructions in SETUP-TOOLS.md or QUICK_START.md" -ForegroundColor Red
    exit 2
}

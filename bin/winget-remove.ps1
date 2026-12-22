Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $false

$PackageListPath = Join-Path (Split-Path -Parent $PSScriptRoot) 'wsl/packages.winget.json'
$PackageList = Get-Content -LiteralPath $PackageListPath -Raw | ConvertFrom-Json
$PackageIds = $PackageList.Sources.Packages.PackageIdentifier | Select-Object -Unique
$NotInstalledExitCode = 0x8A150014
$FailedPackages = @()

foreach ($PackageId in $PackageIds) {
    Write-Host "[WinGet] Removing $PackageId..."
    winget uninstall --id $PackageId --exact --source winget --all-versions
    $ExitCode = $LASTEXITCODE

    if ($ExitCode -eq $NotInstalledExitCode) {
        Write-Host "[WinGet] $PackageId is not installed. Skipping."
    }
    elseif ($ExitCode -ne 0) {
        Write-Warning "[WinGet] Failed to remove $PackageId (exit code $ExitCode)."
        $FailedPackages += $PackageId
    }
}

if ($FailedPackages.Count -gt 0) {
    throw "WinGet failed to remove: $($FailedPackages -join ', ')"
}

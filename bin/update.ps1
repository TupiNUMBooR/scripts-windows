# update.ps1
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'


# === Variables ===
$WslDir = Join-Path (Split-Path -Parent $PSScriptRoot) 'wsl'
$WslUpdateScript = Join-Path $PSScriptRoot 'wsl-update.sh'
$Distro = 'archlinux'


# === PowerShell ===
Write-Host '[PowerShell] Checking execution policy...'

if ((Get-ExecutionPolicy -Scope CurrentUser) -ne 'RemoteSigned') {
    Set-ExecutionPolicy RemoteSigned -Scope CurrentUser -Force
    Write-Host '[PowerShell] Execution policy set to RemoteSigned.'
}


# === PATH ===
Write-Host '[PATH] Configuring tools directory...'

$ToolsDir = $PSScriptRoot
$UserPath = [Environment]::GetEnvironmentVariable('Path', 'User')
$UserPathEntries = @(
    $UserPath -split ';' |
        Where-Object { $_ }
)

if ($ToolsDir -notin $UserPathEntries) {
    $NewUserPath = (@($UserPathEntries) + $ToolsDir) -join ';'

    [Environment]::SetEnvironmentVariable(
        'Path',
        $NewUserPath,
        'User'
    )

    Write-Host "[PATH] Added to user PATH: $ToolsDir"
}
else {
    Write-Host "[PATH] Already in user PATH: $ToolsDir"
}

if ($ToolsDir -notin ($env:Path -split ';')) {
    $env:Path += ";$ToolsDir"
    Write-Host "[PATH] Added to current process PATH: $ToolsDir"
}


# === Windows configuration ===
Write-Host '[Windows] Configuring MPV...'

$MpvDir = Join-Path $env:APPDATA 'mpv'

New-Item -ItemType Directory -Force $MpvDir | Out-Null
Copy-Item "$WslDir\mpv.conf" "$MpvDir\mpv.conf" -Force


# === WSL installation ===
Write-Host '[WSL] Updating WSL...'
wsl --update

Write-Host '[WSL] Checking installed distributions...'
$InstalledDistros = (wsl --list --quiet) -replace "`0", '' |
    ForEach-Object { $_.Trim() }

if ($Distro -notin $InstalledDistros) {
    Write-Host "[WSL] Installing $Distro..."
    wsl --install $Distro --no-launch
}
else {
    Write-Host "[WSL] $Distro is already installed."
}

Write-Host "[WSL] Checking $Distro startup..."
wsl -d $Distro -u root -- true

if ($LASTEXITCODE -ne 0) {
    throw 'WSL is not ready. If a restart is required, restart Windows and run update.cmd again.'
}


# === Windows packages ===
Write-Host '[Winget] Updating package sources...'
winget source update

Write-Host '[Winget] Installing missing packages...'
winget import -i "$WslDir\packages.winget.json" `
    --no-upgrade `
    --accept-package-agreements `
    --accept-source-agreements

Write-Host '[PATH] Refreshing environment...'
$env:Path = @(
    [Environment]::GetEnvironmentVariable('Path', 'Machine')
    [Environment]::GetEnvironmentVariable('Path', 'User')
) -join ';'


# === Git ===
Write-Host '[Git] Configuring global settings...'

git config --global push.autoSetupRemote true
git config --global core.autocrlf input


# === WSL configuration ===
Write-Host "[WSL] Setting default distribution: $Distro"
wsl --set-default $Distro

Write-Host '[WSL] Checking /etc/wsl.conf...'

$NewConfig = (Get-Content "$WslDir\wsl.conf") -join "`n"

$CurrentConfig = (wsl -d $Distro -u root -- sh -c 'test ! -f /etc/wsl.conf || cat /etc/wsl.conf') -join "`n"

if ($LASTEXITCODE -ne 0) {
    throw 'Failed to read wsl.conf.'
}

if ($NewConfig.TrimEnd() -cne $CurrentConfig.TrimEnd()) {
    $NewConfig |
        wsl -d $Distro -u root -- tee /etc/wsl.conf |
        Out-Null

    if ($LASTEXITCODE -ne 0) {
        throw 'Failed to update wsl.conf.'
    }

    Write-Host '[WSL] Updated /etc/wsl.conf. Shutting down WSL...'
    wsl --shutdown
}
else {
    Write-Host '[WSL] /etc/wsl.conf is up to date.'
}


# === WSL update ===
Write-Host '[WSL] Resolving update script path...'

$WslUpdateScriptWindowsPath = $WslUpdateScript -replace '\\', '/'
$WslUpdateScriptPath = wsl -d $Distro -u root -- wslpath -u $WslUpdateScriptWindowsPath

if ($LASTEXITCODE -ne 0 -or -not $WslUpdateScriptPath) {
    throw 'Could not resolve the WSL update script path.'
}

$WslUpdateScriptPath = $WslUpdateScriptPath.Trim()

Write-Host "[WSL] Running $WslUpdateScriptPath..."
wsl -d $Distro -u root -- bash $WslUpdateScriptPath

if ($LASTEXITCODE -ne 0) {
    throw "WSL update failed with exit code $LASTEXITCODE."
}


# === Finish ===
Write-Host ''
Write-Host 'Update completed.'

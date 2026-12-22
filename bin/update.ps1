# update.ps1
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'


# === Variables ===
$WslDir = Join-Path (Split-Path -Parent $PSScriptRoot) 'wsl'
$WslUpdateScript = Join-Path $PSScriptRoot 'wsl-update.sh'
$Distro = 'archlinux'

$WingetImportArgs = @(
    '--no-upgrade'
    '--accept-package-agreements'
    '--accept-source-agreements'
)


# === PowerShell ===
if ((Get-ExecutionPolicy -Scope CurrentUser) -ne 'RemoteSigned') {
    Set-ExecutionPolicy RemoteSigned -Scope CurrentUser -Force
}


# === PATH ===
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

    Write-Host "Added to PATH: $ToolsDir"
}

if ($ToolsDir -notin ($env:Path -split ';')) {
    $env:Path += ";$ToolsDir"
}


# === Windows configuration ===
$MpvDir = Join-Path $env:APPDATA 'mpv'

New-Item -ItemType Directory -Force $MpvDir | Out-Null
Copy-Item "$WslDir\mpv.conf" "$MpvDir\mpv.conf" -Force


# === Windows packages ===
winget source update
winget import -i "$WslDir\packages.winget.json" @WingetImportArgs

$env:Path = @(
    [Environment]::GetEnvironmentVariable('Path', 'Machine')
    [Environment]::GetEnvironmentVariable('Path', 'User')
) -join ';'


# === Git ===
git config --global push.autoSetupRemote true
git config --global core.autocrlf input


# === WSL installation ===
wsl --update
if (-not ((wsl --list --quiet) -replace "`0", '' | ForEach-Object { $_.Trim() } | Where-Object { $_ -eq $Distro })) {
    wsl --install $Distro --no-launch
}
wsl --set-default $Distro


# === WSL configuration ===
$NewConfig = (Get-Content "$WslDir\wsl.conf") -join "`n"

$CurrentConfig = (wsl -d $Distro -u root -- sh -c 'test ! -f /etc/wsl.conf || cat /etc/wsl.conf') -join "`n"

if ($NewConfig.TrimEnd() -cne $CurrentConfig.TrimEnd()) {
    $NewConfig |
        wsl -d $Distro -u root -- tee /etc/wsl.conf |
        Out-Null

    if ($LASTEXITCODE -ne 0) {
        throw 'Failed to update wsl.conf.'
    }

    Write-Host 'Updated /etc/wsl.conf. Shutting down WSL...'
    wsl --shutdown
}
else {
    Write-Host '/etc/wsl.conf is up to date.'
}


# === WSL packages and configuration ===
$WslUpdateScriptWindowsPath = $WslUpdateScript -replace '\\', '/'
$WslUpdateScriptPath = wsl -d $Distro -u root -- wslpath -u $WslUpdateScriptWindowsPath

if ($LASTEXITCODE -ne 0 -or -not $WslUpdateScriptPath) {
    throw 'Could not resolve the WSL update script path.'
}

$WslUpdateScriptPath = $WslUpdateScriptPath.Trim()

wsl -d $Distro -u root -- bash $WslUpdateScriptPath
if ($LASTEXITCODE -ne 0) {
    throw "WSL update failed with exit code $LASTEXITCODE."
}


# === Finish ===
Write-Host ''
Write-Host 'Update completed.'


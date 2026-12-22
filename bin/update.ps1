Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
# update.ps1

#region Variables

$WslDir = Join-Path (Split-Path -Parent $PSScriptRoot) 'wsl'
$WslUpdateScript = Join-Path $PSScriptRoot 'wsl-update.sh'
$Distro = 'archlinux'

$WingetImportArgs = @(
    '--no-upgrade'
    '--accept-package-agreements'
    '--accept-source-agreements'
)

#endregion

#region PowerShell

if ((Get-ExecutionPolicy -Scope CurrentUser) -ne 'RemoteSigned') {
    Set-ExecutionPolicy RemoteSigned -Scope CurrentUser -Force
}

#endregion

#region PATH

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

#endregion

#region Windows configuration

$MpvDir = Join-Path $env:APPDATA 'mpv'

New-Item -ItemType Directory -Force $MpvDir | Out-Null
Copy-Item "$WslDir\mpv.conf" "$MpvDir\mpv.conf" -Force

#endregion

#region Windows packages

winget source update
winget import -i "$WslDir\packages.winget.json" @WingetImportArgs

# winget import -i "$WslDir\packages-full.winget.json" @WingetImportArgs

#endregion

#region Git

git config --global push.autoSetupRemote true
git config --global core.autocrlf input

#endregion

#region WSL installation

wsl --update
if (-not ((wsl --list --quiet) -replace "`0", '' | ForEach-Object { $_.Trim() } | Where-Object { $_ -eq $Distro })) {
    wsl --install $Distro
}
wsl --set-default $Distro

#endregion

#region WSL configuration

Get-Content "$WslDir\wsl.conf" -Raw |
    wsl -d $Distro -u root -- tee /etc/wsl.conf |
    Out-Null

wsl --terminate $Distro

#endregion

#region WSL packages and configuration

$WslUpdateScriptWindowsPath = $WslUpdateScript -replace '\\', '/'
$WslUpdateScriptPath = wsl -d $Distro -- wslpath -u $WslUpdateScriptWindowsPath

if ($LASTEXITCODE -ne 0 -or -not $WslUpdateScriptPath) {
    throw 'Could not resolve the WSL update script path.'
}

$WslUpdateScriptPath = $WslUpdateScriptPath.Trim()

wsl -d $Distro -- bash $WslUpdateScriptPath
if ($LASTEXITCODE -ne 0) {
    throw "WSL update failed with exit code $LASTEXITCODE."
}

#endregion

#region Finish

Write-Host ''
Write-Host 'Update completed.'

#endregion

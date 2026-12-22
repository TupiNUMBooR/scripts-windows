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


# === WSL startup check ===
function Invoke-WslSetup {
    # Windows PowerShell can turn native stderr into a terminating error under Stop.
    $ErrorActionPreference = 'Continue'
    $Output = wsl @args 2>&1 | ForEach-Object {
        $Line = "$_" -replace "`0", ''
        Write-Host $Line
        $Line
    }
    $ExitCode = $LASTEXITCODE

    # WSL can print the Windows restart message and still return zero.
    $RestartMessage = [System.ComponentModel.Win32Exception]::new(3010).Message
    if ($ExitCode -in @(3010, 0x80070BC2) -or
        ($RestartMessage -and ($Output -join "`n").Contains($RestartMessage))) {
        Write-Warning 'A Windows restart is required. Restart Windows, then run update.cmd again.'
        exit 3010
    }

    if ($ExitCode -ne 0) {
        throw "wsl $($args -join ' ') failed with exit code $ExitCode."
    }
}

$InstalledDistros = & {
    $ErrorActionPreference = 'Continue'
    wsl --list --quiet 2>$null | ForEach-Object { ($_ -replace "`0", '').Trim() }
}
if ($Distro -notin $InstalledDistros) {
    Invoke-WslSetup --install $Distro --no-launch
}
Invoke-WslSetup --update
Invoke-WslSetup -d $Distro -u root '--' true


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


# === WSL configuration ===
wsl --set-default $Distro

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


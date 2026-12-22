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


# === ShareX configuration ===
# Restore before WinGet can launch ShareX for the first time.
$ShareXBackup = Join-Path $WslDir 'ShareX-19.0.2-WOLF-WIN-backup.sxb'

if (-not (Test-Path -LiteralPath $ShareXBackup -PathType Leaf)) {
    Write-Warning "ShareX backup not found: $ShareXBackup"
}
elseif (Get-Process -Name ShareX -ErrorAction SilentlyContinue) {
    Write-Warning 'ShareX is running. Close it before running the update to restore its settings.'
}
else {
    $ShareXDir = Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'ShareX'
    $ShareXConfigFiles = @('ApplicationConfig.json', 'HotkeysConfig.json', 'UploadersConfig.json')

    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $ShareXArchive = [IO.Compression.ZipFile]::OpenRead($ShareXBackup)
    try {
        $ShareXEntries = foreach ($FileName in $ShareXConfigFiles) {
            $Entry = $ShareXArchive.GetEntry($FileName)
            if ($null -eq $Entry) {
                throw "ShareX backup is missing $FileName."
            }
            $Entry
        }

        New-Item -ItemType Directory -Force $ShareXDir | Out-Null
        foreach ($Entry in $ShareXEntries) {
            $Destination = Join-Path $ShareXDir $Entry.Name
            [IO.Compression.ZipFileExtensions]::ExtractToFile($Entry, $Destination, $true)
        }
    }
    finally {
        $ShareXArchive.Dispose()
    }
    Write-Host "Restored ShareX settings: $ShareXDir"
}


# === Windows packages ===
winget source update
winget import -i "$WslDir\packages.winget.json" @WingetImportArgs


# === Git ===
git config --global push.autoSetupRemote true
git config --global core.autocrlf input


# === WSL installation ===
wsl --update
if (-not ((wsl --list --quiet) -replace "`0", '' | ForEach-Object { $_.Trim() } | Where-Object { $_ -eq $Distro })) {
    wsl --install $Distro
}
wsl --set-default $Distro


# === WSL configuration ===
Get-Content "$WslDir\wsl.conf" -Raw |
    wsl -d $Distro -u root -- tee /etc/wsl.conf |
    Out-Null

wsl --terminate $Distro


# === WSL packages and configuration ===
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


# === Finish ===
Write-Host ''
Write-Host 'Update completed.'


@echo off
setlocal DisableDelayedExpansion
set "TOOLS_SETUP_BIN=%~dp0."
powershell.exe -NoProfile -Command ^
    "$ErrorActionPreference = 'Stop';" ^
    "Write-Host '[PowerShell] Setting execution policy to Bypass for the current user...';" ^
    "Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy Bypass -Force;" ^
    "Write-Host '[PowerShell] Execution policy set to Bypass.';" ^
    "$ToolsDir = [IO.Path]::GetFullPath($env:TOOLS_SETUP_BIN);" ^
    "$PathEntries = @([Environment]::GetEnvironmentVariable('Path', 'User') -split ';' | Where-Object { $_ });" ^
    "if ($ToolsDir -notin $PathEntries) {" ^
    "    $NewPath = ($PathEntries + $ToolsDir) -join ';';" ^
    "    [Environment]::SetEnvironmentVariable('Path', $NewPath, 'User');" ^
    "    Write-Host ('[PATH] Added to user PATH: ' + $ToolsDir);" ^
    "} else {" ^
    "    Write-Host ('[PATH] Already in user PATH: ' + $ToolsDir);" ^
    "}"

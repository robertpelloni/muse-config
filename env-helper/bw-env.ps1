# bw-env.ps1 — Bitwarden env injector (Windows / PowerShell 5.1+).
#
# Pulls credential values from Bitwarden AT RUNTIME and sets them as
# environment variables in the CALLING PowerShell session (process scope).
# Values are never written to any file, never printed, never logged.
# Only variable NAMES and OK/MISSING results are printed.
#
# The master password is typed by Robert into Bitwarden's OWN unlock
# prompt (`bw unlock --raw`). This script never sees, stores, or logs it.
# The resulting session key is held only in this session's BW_SESSION
# environment variable, in memory, for as long as the session lives.
#
# Usage (from the folder this script lives in, or any folder):
#   .\bw-env.ps1                      # all names in names.map
#   .\bw-env.ps1 HUGGINGFACE_TOKEN    # just the named variables
#   .\bw-env.ps1 -Check               # names + found/missing only; sets nothing
#   .\bw-env.ps1 -Sync                # bw sync first (fresh vault copy)
#
# Exit codes: 0 = every requested name resolved, 1 = bw CLI missing,
# 2 = not logged in (run `bw login` yourself first), 3 = some names missing.

[CmdletBinding()]
param(
    [Parameter(Position = 0, ValueFromRemainingArguments = $true)]
    [string[]]$Names,
    [string]$MapFile = (Join-Path $PSScriptRoot 'names.map'),
    [switch]$Check,
    [switch]$Sync
)

$ErrorActionPreference = 'Stop'

function Get-BwStatus {
    $raw = & bw status 2>$null
    if ($LASTEXITCODE -ne 0 -or -not $raw) { return 'unknown' }
    try { return ($raw | ConvertFrom-Json).status } catch { return 'unknown' }
}

function Read-NameMap {
    param([string]$Path)
    $map = [ordered]@{}
    foreach ($line in Get-Content -LiteralPath $Path) {
        $t = $line.Trim()
        if ($t -eq '' -or $t.StartsWith('#')) { continue }
        $eq = $t.IndexOf('=')
        if ($eq -lt 1) { continue }
        $map[$t.Substring(0, $eq).Trim()] = $t.Substring($eq + 1).Trim()
    }
    return $map
}

# --- bw CLI present? -------------------------------------------------------
if (-not (Get-Command bw -ErrorAction SilentlyContinue)) {
    Write-Host 'bw-env: Bitwarden CLI (bw) not found on PATH.'
    Write-Host 'Install it (see env-helper\README.md), then run: bw login'
    exit 1
}

# --- vault state -----------------------------------------------------------
$status = Get-BwStatus
if ($status -eq 'unauthenticated' -or $status -eq 'unknown') {
    Write-Host 'bw-env: Bitwarden is not logged in on this machine.'
    Write-Host 'Run this yourself (your credentials, your step):  bw login'
    exit 2
}
if ($status -eq 'locked') {
    Write-Host 'bw-env: vault is locked - Bitwarden will now ask for your master password itself.'
    # bw reads the password from the console via its own prompt and prints
    # ONLY the session key. The password never passes through this script.
    $session = & bw unlock --raw
    if ($LASTEXITCODE -ne 0 -or -not $session) {
        Write-Host 'bw-env: unlock did not complete. Nothing was set.'
        exit 2
    }
    [Environment]::SetEnvironmentVariable('BW_SESSION', $session, 'Process')
    $session = $null
}
if ($Sync) { & bw sync --quiet 2>$null | Out-Null }

# --- resolve names ---------------------------------------------------------
$map = Read-NameMap -Path $MapFile
if (-not $Names -or $Names.Count -eq 0) { $Names = @($map.Keys) }

$okCount = 0
$missing = @()
foreach ($name in $Names) {
    if (-not $map.Contains($name)) {
        Write-Host ("MISSING  {0}  (not in names.map)" -f $name)
        $missing += $name
        continue
    }
    $item = $map[$name]
    $value = $null
    try {
        $value = & bw get password $item 2>$null
    } catch {
        $value = $null
    }
    if ($LASTEXITCODE -ne 0 -or [string]::IsNullOrEmpty($value)) {
        Write-Host ("MISSING  {0}  (no Bitwarden item named '{1}')" -f $name, $item)
        $missing += $name
        continue
    }
    if (-not $Check) {
        [Environment]::SetEnvironmentVariable($name, $value, 'Process')
    }
    $value = $null
    $okCount++
    if ($Check) { Write-Host ("FOUND    {0}" -f $name) }
    else        { Write-Host ("OK       {0}" -f $name) }
}

Write-Host ("bw-env: {0} resolved, {1} missing." -f $okCount, $missing.Count)
if ($missing.Count -gt 0) { exit 3 }
exit 0

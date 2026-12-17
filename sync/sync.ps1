# sync.ps1 — PowerShell twin of sync.sh for the Windows machines (pink, laptop).
#
# Modes:
#   .\sync.ps1            Dry-run (DEFAULT): print what would change, change nothing.
#   .\sync.ps1 -Pull      Copy the machine's standard files INTO the repo layout.
#   .\sync.ps1 -Push      Copy the repo's config\ files OUT to the machine.
#   .\sync.ps1 -Pull -Commit   Also git add + commit after a pull.
#
# Safety: refuses secret-pattern filenames (same list as .gitignore);
# never touches private SSH keys.
param(
  [switch]$Pull,
  [switch]$Push,
  [switch]$Commit,
  [string]$SystemDir = "$HOME\workspace\system"
)

$RepoDir = Split-Path -Parent $PSScriptRoot
$Mode = if ($Pull) { "pull" } elseif ($Push) { "push" } else { "dry-run" }

$Files = @(
  "ssh_config_fleet", "ssh_config_viabox", "ssh-fleet-access.md",
  "language-policy-2026-12-16.md", "graduated-autonomy-policy-2026-12-12.md",
  "sidechat-memory-protocol.md", "bible2-api-push.py", "popup-census.py",
  "procexp-launch.ps1", "silence-pass.ps1", "cold-archive-silent.vbs",
  "soak-silent.vbs"
)

function Test-SecretName($name) {
  return $name -match '(?i)(secret|credential|\.pem$|\.key$|\.token$|^token.*\.json$|^\.env|\.env$|^id_(rsa|ed25519|ecdsa|dsa))'
}

function Copy-One($src, $dst) {
  if (Test-SecretName (Split-Path -Leaf $src)) { Write-Host "SKIP (secret-pattern name): $src"; return }
  if ($Mode -eq "dry-run") {
    if ((Test-Path $dst) -and ((Get-FileHash $src).Hash -eq (Get-FileHash $dst).Hash)) {
      Write-Host "same:       $src"
    } else {
      Write-Host "would copy: $src -> $dst"
    }
  } else {
    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $dst) | Out-Null
    Copy-Item $src $dst -Force
    Write-Host "copied:     $src -> $dst"
  }
}

Write-Host "muse-config sync - mode: $Mode"
Write-Host "repo:   $RepoDir"
Write-Host "system: $SystemDir`n"

foreach ($f in $Files) {
  if ($Mode -eq "push") {
    $src = Join-Path $RepoDir "config\$f"; $dst = Join-Path $SystemDir $f
  } else {
    $src = Join-Path $SystemDir $f; $dst = Join-Path $RepoDir "config\$f"
  }
  if (Test-Path $src) { Copy-One $src $dst } else { Write-Host "missing: $src" }
}

if ($Mode -eq "pull") {
  Write-Host ""
  git -C $RepoDir status --short
  if ($Commit) {
    git -C $RepoDir add -A
    git -C $RepoDir commit -m "sync: standard files from $env:COMPUTERNAME $(Get-Date -Format yyyy-MM-dd)"
    Write-Host "Committed locally. Push deliberately: git -C `"$RepoDir`" push"
  }
}

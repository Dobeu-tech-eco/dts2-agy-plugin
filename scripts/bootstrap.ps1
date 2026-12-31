<#
.SYNOPSIS
  One-command bootstrap for the DTS2 Antigravity plugin on Windows.
.DESCRIPTION
  Clones (or fast-forwards) the DTS2 marketplace/plugin repository into
  %USERPROFILE%\dts2-agy-plugin and registers it in
  %USERPROFILE%\.gemini\config\plugins.json so Antigravity loads the plugin
  and all bundled skills across every workspace on this machine.
.EXAMPLE
  irm https://raw.githubusercontent.com/Dobeu-tech-eco/dts2-agy-plugin/main/scripts/bootstrap.ps1 | iex
#>

param(
  [string]$RepoUrl = "https://github.com/Dobeu-tech-eco/dts2-agy-plugin.git",
  [string]$InstallDir = (Join-Path $env:USERPROFILE "dts2-agy-plugin")
)

$ErrorActionPreference = "Stop"

Write-Host "==> Bootstrapping DTS2 Antigravity plugin..." -ForegroundColor Cyan

if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
  throw "git is required on PATH. Install Git for Windows and re-run."
}

if (Test-Path (Join-Path $InstallDir ".git")) {
  Write-Host "==> Existing clone found at $InstallDir; pulling latest..."
  git -C $InstallDir pull --ff-only
} else {
  Write-Host "==> Cloning $RepoUrl into $InstallDir..."
  git clone $RepoUrl $InstallDir
}

# Resolve the folder containing plugin.json (supports repo root or plugins/dts2).
$pluginParent = $null
if (Test-Path (Join-Path $InstallDir "plugin.json")) {
  $pluginParent = Split-Path -Parent $InstallDir
  $includeOnly = Split-Path -Leaf $InstallDir
} elseif (Test-Path (Join-Path $InstallDir "plugins")) {
  $pluginParent = Join-Path $InstallDir "plugins"
  $includeOnly = $null
} else {
  throw "Could not locate plugin.json or plugins/ inside $InstallDir."
}

# Convert to a ~/ home-relative path for portability.
$homeNorm = $env:USERPROFILE.TrimEnd('\', '/')
$relParent = $pluginParent
if ($pluginParent.StartsWith($homeNorm, [System.StringComparison]::OrdinalIgnoreCase)) {
  $suffix = $pluginParent.Substring($homeNorm.Length).TrimStart('\', '/') -replace '\\', '/'
  $relParent = if ($suffix) { "~/$suffix" } else { "~" }
}

$configDir = Join-Path $env:USERPROFILE ".gemini\config"
New-Item -ItemType Directory -Path $configDir -Force | Out-Null
$pluginsJsonPath = Join-Path $configDir "plugins.json"

$doc = if (Test-Path $pluginsJsonPath) {
  Get-Content $pluginsJsonPath -Raw | ConvertFrom-Json
} else {
  [pscustomobject]@{ entries = @() }
}

if (-not $doc.PSObject.Properties["entries"]) {
  $doc | Add-Member -MemberType NoteProperty -Name entries -Value @()
}

$entries = @($doc.entries)
$already = $entries | Where-Object { $_.path -eq $relParent }
if (-not $already) {
  $newEntry = if ($includeOnly) {
    [pscustomobject]@{ path = $relParent; include_only = @($includeOnly) }
  } else {
    [pscustomobject]@{ path = $relParent }
  }
  $entries += $newEntry
  $doc.entries = $entries
  $doc | ConvertTo-Json -Depth 6 | Set-Content -Path $pluginsJsonPath -Encoding UTF8
  Write-Host "==> Registered $relParent in $pluginsJsonPath" -ForegroundColor Green
} else {
  Write-Host "==> $relParent is already registered in $pluginsJsonPath" -ForegroundColor Yellow
}

if (Get-Command agy -ErrorAction SilentlyContinue) {
  Write-Host "==> Validating plugin with agy CLI..."
  agy plugin validate $InstallDir
} else {
  Write-Host "Note: 'agy' CLI not found on PATH. Open or restart the Antigravity App to load the plugin." -ForegroundColor Yellow
}

Write-Host "==> Done! DTS2 plugin and all bundled skills are ready and will auto-sync on SessionStart." -ForegroundColor Green

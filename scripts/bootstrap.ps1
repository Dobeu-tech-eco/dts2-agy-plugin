<#
.SYNOPSIS
  One-command bootstrap for the DTS2 Antigravity plugin on Windows.
.DESCRIPTION
  Clones (or fast-forwards) the DTS2 Antigravity plugin repository directly into
  %USERPROFILE%\.gemini\config\plugins\dts2 so Antigravity discovers it across
  every workspace and auto-syncs from GitHub on SessionStart.
.EXAMPLE
  irm https://raw.githubusercontent.com/Dobeu-tech-eco/dts2-agy-plugin/main/scripts/bootstrap.ps1 | iex
#>

param(
  [string]$RepoUrl = "https://github.com/Dobeu-tech-eco/dts2-agy-plugin.git",
  [string]$InstallDir = (Join-Path $env:USERPROFILE ".gemini\config\plugins\dts2")
)

$ErrorActionPreference = "Stop"

Write-Host "==> Bootstrapping DTS2 Antigravity plugin..." -ForegroundColor Cyan

if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
  throw "git is required on PATH. Install Git for Windows and re-run."
}

$pluginsRoot = Split-Path -Parent $InstallDir
New-Item -ItemType Directory -Path $pluginsRoot -Force | Out-Null

if (Test-Path (Join-Path $InstallDir ".git")) {
  Write-Host "==> Existing git clone found at $InstallDir; pulling latest..."
  git -C $InstallDir pull --ff-only
} elseif (Test-Path $InstallDir) {
  Write-Host "==> Replacing non-git copy at $InstallDir with live git clone..."
  Remove-Item $InstallDir -Recurse -Force
  git clone $RepoUrl $InstallDir
} else {
  Write-Host "==> Cloning $RepoUrl into $InstallDir..."
  git clone $RepoUrl $InstallDir
}

if (Get-Command agy -ErrorAction SilentlyContinue) {
  Write-Host "==> Validating plugin with agy CLI..."
  agy plugin validate --strict $InstallDir
  agy plugin list | Select-String -Pattern 'dts2'
} else {
  Write-Host "Note: 'agy' CLI not found on PATH. Open or restart the Antigravity App to load the plugin." -ForegroundColor Yellow
}

Write-Host "==> Done! DTS2 plugin and all bundled skills are active at $InstallDir and will auto-sync on SessionStart." -ForegroundColor Green

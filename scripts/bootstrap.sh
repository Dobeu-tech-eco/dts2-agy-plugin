#!/usr/bin/env bash
# One-command bootstrap for the DTS2 Antigravity plugin on macOS / Linux.
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/Dobeu-tech-eco/dts2-agy-plugin/main/scripts/bootstrap.sh | bash
set -euo pipefail

REPO_URL="${DTS2_REPO_URL:-https://github.com/Dobeu-tech-eco/dts2-agy-plugin.git}"
INSTALL_DIR="${DTS2_INSTALL_DIR:-$HOME/.gemini/config/plugins/dts2}"

echo "==> Bootstrapping DTS2 Antigravity plugin..."

command -v git >/dev/null 2>&1 || { echo "Error: git is required." >&2; exit 1; }

mkdir -p "$(dirname "$INSTALL_DIR")"

if [ -d "$INSTALL_DIR/.git" ]; then
  echo "==> Existing git clone found at $INSTALL_DIR; pulling latest..."
  git -C "$INSTALL_DIR" pull --ff-only
elif [ -d "$INSTALL_DIR" ]; then
  echo "==> Replacing non-git copy at $INSTALL_DIR with live git clone..."
  rm -rf "$INSTALL_DIR"
  git clone "$REPO_URL" "$INSTALL_DIR"
else
  echo "==> Cloning $REPO_URL into $INSTALL_DIR..."
  git clone "$REPO_URL" "$INSTALL_DIR"
fi

export PATH="$HOME/.local/bin:/opt/homebrew/bin:/usr/local/bin:$PATH"
if command -v agy >/dev/null 2>&1; then
  echo "==> Validating plugin with agy CLI..."
  agy plugin validate --strict "$INSTALL_DIR"
  agy plugin list | grep -iE 'dts2' || true
else
  echo "Note: 'agy' CLI not found on PATH. Open or restart the Antigravity App to load the plugin."
fi

echo "==> Done! DTS2 plugin and all bundled skills are active at $INSTALL_DIR and will auto-sync on SessionStart."

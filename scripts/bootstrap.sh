#!/usr/bin/env bash
# One-command bootstrap for the DTS2 Antigravity plugin on macOS / Linux.
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/Dobeu-tech-eco/dts2-agy-plugin/main/scripts/bootstrap.sh | bash
set -euo pipefail

REPO_URL="${DTS2_REPO_URL:-https://github.com/Dobeu-tech-eco/dts2-agy-plugin.git}"
INSTALL_DIR="${DTS2_INSTALL_DIR:-$HOME/dts2-agy-plugin}"

echo "==> Bootstrapping DTS2 Antigravity plugin..."

command -v git >/dev/null 2>&1 || { echo "Error: git is required." >&2; exit 1; }
command -v python3 >/dev/null 2>&1 || { echo "Error: python3 is required." >&2; exit 1; }

if [ -d "$INSTALL_DIR/.git" ]; then
  echo "==> Existing clone found at $INSTALL_DIR; pulling latest..."
  git -C "$INSTALL_DIR" pull --ff-only
else
  echo "==> Cloning $REPO_URL into $INSTALL_DIR..."
  git clone "$REPO_URL" "$INSTALL_DIR"
fi

if [ -f "$INSTALL_DIR/plugin.json" ]; then
  PLUGIN_PARENT="$(dirname "$INSTALL_DIR")"
  INCLUDE_ONLY="$(basename "$INSTALL_DIR")"
elif [ -d "$INSTALL_DIR/plugins" ]; then
  PLUGIN_PARENT="$INSTALL_DIR/plugins"
  INCLUDE_ONLY=""
else
  echo "Error: Could not locate plugin.json or plugins/ inside $INSTALL_DIR." >&2
  exit 1
fi

REL_PARENT="${PLUGIN_PARENT/#$HOME/\~}"
CONFIG_DIR="$HOME/.gemini/config"
mkdir -p "$CONFIG_DIR"
PLUGINS_JSON="$CONFIG_DIR/plugins.json"

python3 - "$PLUGINS_JSON" "$REL_PARENT" "$INCLUDE_ONLY" <<'PY'
import json, pathlib, sys

path = pathlib.Path(sys.argv[1])
rel_parent = sys.argv[2]
include_only = sys.argv[3]

if path.exists():
    doc = json.loads(path.read_text(encoding="utf-8"))
else:
    doc = {}

entries = doc.setdefault("entries", [])
if not any(isinstance(e, dict) and e.get("path") == rel_parent for e in entries):
    entry = {"path": rel_parent}
    if include_only:
        entry["include_only"] = [include_only]
    entries.append(entry)
    path.write_text(json.dumps(doc, indent=2) + "\n", encoding="utf-8")
    print(f"==> Registered {rel_parent} in {path}")
else:
    print(f"==> {rel_parent} is already registered in {path}")
PY

if command -v agy >/dev/null 2>&1; then
  echo "==> Validating plugin with agy CLI..."
  agy plugin validate "$INSTALL_DIR"
else
  echo "Note: 'agy' CLI not found on PATH. Open or restart the Antigravity App to load the plugin."
fi

echo "==> Done! DTS2 plugin and all bundled skills are ready and will auto-sync on SessionStart."

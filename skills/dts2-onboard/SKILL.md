---
name: dts2-onboard
description: "Install, sync, and onboard the Dobeu Tech dts2/dt harness and marketplace across Antigravity (live GitHub auto-sync on any new machine), Claude Code, and Grok Build. Use when setting up a brand-new machine, installing or syncing dts2/dt harness or dts2-marketplace, or running the install and /dt:onboard (or /dts2:onboard) sequence."
---

# dts2-onboard — Install, sync, and onboard the dt/dts2 harness

One-time setup and cross-machine sync for the Dobeu Tech Solutions harness. Supports **Antigravity** (live GitHub-synced plugin across your user profile), **Claude Code** (marketplace plugin `dt@dts2`), and **Grok Build** equivalents. Idempotent: always check current state before acting. Handles legacy names (`dts2`, `dts2-harness`, short `dts2-market`).

## Prerequisites

Confirm these before starting (ask user or check if shell access):

- Antigravity App / `agy` CLI, Claude Code with plugin support, or Grok Build CLI
- `git`
- `gh` CLI (for later PR features)
- Python 3.10+ (`python` / `python3`)

## Official names (current)

| Item | Name | Notes |
|------|------|-------|
| Antigravity Repo | `https://github.com/Dobeu-tech-eco/dts2-agy-plugin.git` | Live-synced Antigravity plugin repo (includes `bootstrap.ps1`, `bootstrap.sh`, `hooks.json`, all DTS2 skills). |
| Claude Marketplace | `Dobeu-tech-eco/dts2-marketplace` | GitHub repo. Short form `dts2` or `dts2-market` may appear in older docs. |
| Claude Plugin | `dt@dts2` | Renamed from `dts2` in 5.0.0. Commands are `/dt:<name>`. Legacy: `dts2@dts2` or `dts2@dts2-market`. |
| Onboard | `/dt:onboard` | User-only skill. Explains roles/commands; writes nothing until user picks. Legacy: `/dts2:onboard`. |

If the user supplies older names, map them and proceed with official ones. Mention the rename once.

---

## Workflow A: Antigravity (Brand-New Machine / Live GitHub Auto-Sync)

When onboarding a new machine logged into the user's AGY account (no attached zip files needed):

1. **Check current plugin state**
   - Run `agy plugin list` (or inspect `~/.gemini/config/plugins.json` and `~/.gemini/config/plugins/`).
   - If `dts2` is already registered and linked to a git clone, run `git -C ~/dts2-agy-plugin pull --ff-only` and skip to Step 4.

2. **Bootstrap live GitHub sync (recommended)**
   - **Windows (PowerShell):**
     ```powershell
     irm https://raw.githubusercontent.com/Dobeu-tech-eco/dts2-agy-plugin/main/scripts/bootstrap.ps1 | iex
     ```
   - **macOS / Linux:**
     ```bash
     curl -fsSL https://raw.githubusercontent.com/Dobeu-tech-eco/dts2-agy-plugin/main/scripts/bootstrap.sh | bash
     ```
   - What this does: clones `https://github.com/Dobeu-tech-eco/dts2-agy-plugin.git` into `~/dts2-agy-plugin`, registers it in `~/.gemini/config/plugins.json` (never touching `~/.gemini/config/config.json`), and activates the `SessionStart` auto-sync hook (`scripts/auto_sync.py`) so future GitHub updates pull automatically every 30 minutes.

3. **Alternative: Snapshot install via `agy` CLI**
   - If the user prefers a static snapshot instead of live GitHub sync:
     ```bash
     agy plugin install https://github.com/Dobeu-tech-eco/dts2-agy-plugin
     ```

4. **Verify**
   - Run `agy plugin validate ~/dts2-agy-plugin` and `agy plugin list`.
   - Confirm the `dts2` plugin and its bundled skills (`onboard`, `go`, `setup`, `check-in`, etc.) are active.
   - Recommend next: `setup` (in a repo), `check-in`, or `machine-prep`.

---

## Workflow B: Claude Code

Run these in order inside Claude Code (or via `claude` CLI if available and non-interactive). Check status first.

1. **Check marketplace**
   - `/plugin marketplace list` (or `claude plugin marketplace list`)
   - If `dts2` or `dts2-marketplace` is absent:
     ```
     /plugin marketplace add Dobeu-tech-eco/dts2-marketplace
     ```

2. **Check plugin**
   - `/plugin list` (or equivalent)
   - If `dt` is not installed:
     ```
     /plugin install dt@dts2
     ```
   - If an old `dts2` or `dts2-harness` is present, uninstall it first:
     ```
     /plugin uninstall dts2@dts2
     ```

3. **Reload**
   - `/reload-plugins` (or restart Claude Code)

4. **Onboard**
   - `/dt:onboard`
   - It is user-only (never auto-starts). Let the user interact. It recommends next steps and may optionally add hooks.

5. **Verify**
   - Confirm `/dt:check-in` or `/dt:onboard` responds without "unknown command".
   - Recommend next: `/dt:setup` (in a repo) to approve an end state and scaffold `.harness/`.

---

## Workflow C: Grok Build / other agents

Grok Build has its own marketplace (`grok plugin marketplace add ...`). The full dts2 harness is Claude-Code-native (with Antigravity native plugin support above).

- If the user is in Grok and wants the harness, output the Claude Code commands above and note that full functionality requires Claude Code or Antigravity.
- For pure Grok instruction-edition pieces (if present in the marketplace), follow Grok's `grok plugin` CLI.

---

## Idempotency and migration

- Re-running is safe. Skip already-completed steps.
- Never copy or overwrite `~/.gemini/config/config.json` across machines.
- Migration from pre-5.0 Claude Code: uninstall old plugin name, update marketplace, install `dt@dts2`, reload, then `/dt:onboard`. Settings and `.harness/` state are preserved.
- Never delete user data. Uninstall only the old plugin package.

## Output style

- Show exact commands in code blocks.
- State what you checked and what you skipped.
- After successful install + onboard, list the top 3 next commands (`/dt:setup`, `/dt:check-in`, `/dt:machine-prep`).
- If a command fails, surface the error and the most likely fix (auth, network, wrong name, CLI not in PATH).

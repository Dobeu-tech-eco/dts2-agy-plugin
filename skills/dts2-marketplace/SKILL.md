---
name: dts2-marketplace
description: Reference and orchestrate the Dobeu Tech Solutions DTS2 marketplace (`dobeu-tech-eco/dts2-marketplace`), including its three plugins (`dts2-harness`, `dts2-runtime`, `dt-cursor`) and 28 core skills. Use when the user asks about DTS2 commands, plugin marketplace setup, installing or locating DTS2 skills, or running DTS2 workflows like dpp, dpp-full, autopilot, fullauto, repo-sweep, pr-sweep, incidents, fleet, composio, or ship.
file_names:
    - SKILL.md
---
# DTS2 Marketplace

Quick-reference and workflow router for `https://github.com/dobeu-tech-eco/dts2-marketplace`.

## Marketplace Structure

The repository ships three plugins configured via `.claude-plugin/marketplace.json` and `.cursor-plugin/marketplace.json`:

* **dts2-harness** (`plugins/dts2-harness/skills/`) - Claude Code harness plugin with 28 unprefixed skills plus `go`.
* **dts2-runtime** (`plugins/dts2-runtime/skills/`) - Runtime plugin with 28 unprefixed skills plus `go`, hooks, evals, SDK, and tests.
* **dt-cursor** (`plugins/dt-cursor/skills/`) - Cursor plugin with 29 `dt-`-prefixed skills (`dt` plus `dt-<skill>`).

## Included Skills (28 Core Workflows)

* **Execution & Loops:** `autopilot`, `fullauto`, `loop`, `run`, `steer`, `cooldown`, `check-in`, `ship`
* **Planning & Delivery:** `dpp`, `dpp-full`, `feature`, `gtm`, `action-items`
* **Maintenance & Sweeps:** `pr-sweep`, `repo-sweep`, `incidents`, `fleet`
* **Knowledge & Guidance:** `ask-expert`, `knowledge`, `learn`, `evolve`, `find-skills`, `model`
* **Setup & Integrations:** `setup`, `onboard`, `machine-prep`, `composio`, `sdk`

## When to Use

* User asks to install, inspect, or update the `dts2-marketplace` plugin marketplace.
* User references any DTS2 workflow skill (e.g., `/dpp`, `/autopilot`, `/pr-sweep`, `/dt-ship`).
* User wants to save a specific DTS2 `SKILL.md` from `dobeu-tech-eco/dts2-marketplace` into Gemini as a standalone skill.

## Workflow

1. **Locate the source skill:** Use GitHub access on `dobeu-tech-eco/dts2-marketplace` at `plugins/<plugin>/skills/<skill-name>/SKILL.md` (use `dt-<skill-name>` for `dt-cursor`).
2. **Respect plugin differences:** Check whether the user is targeting Claude Code (`dts2-harness` / `dts2-runtime`) or Cursor (`dt-cursor`) before giving install commands or skill paths.
3. **Install / register locally when requested:**
   * Claude Code: `claude plugin marketplace add https://github.com/dobeu-tech-eco/dts2-marketplace.git`
   * Or clone locally and run `install.sh` (macOS/Linux) or `install.ps1` (Windows).
4. **Promote individual skills:** When the user asks to save specific DTS2 skills into Gemini, fetch the exact `SKILL.md` for those skills and save each as its own validated skill.

## Gotchas

* The `dt-cursor` plugin prefixes every skill with `dt-` (and uses `dt` in place of `go`), while `dts2-harness` and `dts2-runtime` use unprefixed names.
* Avoid bulk-saving all ~85 duplicate skill copies across the three plugins into Gemini; keep this index skill and only promote specific individual skills when needed.

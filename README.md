# DTS2 Harness & Marketplace Plugin for Antigravity

Portable Antigravity plugin bundling the **Dobeu Tech Solutions DTS2** harness:
- **`dts2-onboard`** skill (Antigravity live-sync + Claude Code + Grok Build onboarding, with evals)
- **30 DTS2 workflow skills** (`go`, `setup`, `run`, `dpp`, `dpp-full`, `autopilot`, `fullauto`, `ship`, `check-in`, `pr-sweep`, `repo-sweep`, `onboard`, `dts2-marketplace`, `action-items`, `ask-expert`, `composio`, `cooldown`, `evolve`, `feature`, `find-skills`, `fleet`, `gtm`, `incidents`, `knowledge`, `learn`, `loop`, `machine-prep`, `model`, `sdk`, `steer`)
- **Always-on rules** (`rules/AGENTS.md`) for marketplace sync + Dobeu Tech ecosystem standards
- **Automatic GitHub sync** (`hooks.json` + `scripts/auto_sync.py`) that fast-forwards the plugin on `SessionStart` (throttled to every 30 minutes)

---

## Brand-New Machine Setup (One Command, Zero Attachments)

After signing into your Google / Antigravity account on a new machine, run **one** command to clone the repo, register it across your user profile (`~/.gemini/config/plugins.json`), and enable automatic GitHub sync:

### Windows (PowerShell)
```powershell
irm https://raw.githubusercontent.com/Dobeu-tech-eco/dts2-agy-plugin/main/scripts/bootstrap.ps1 | iex
```

### macOS / Linux (Bash)
```bash
curl -fsSL https://raw.githubusercontent.com/Dobeu-tech-eco/dts2-agy-plugin/main/scripts/bootstrap.sh | bash
```

> **Alternative (snapshot install via `agy` CLI):**
> ```bash
> agy plugin install https://github.com/Dobeu-tech-eco/dts2-agy-plugin
> ```
> Note: `agy plugin install` installs a static snapshot. The bootstrap script above links `~/.gemini/config/plugins.json` directly to a local git clone so `scripts/auto_sync.py` keeps every skill updated automatically whenever you push to GitHub.

---

## First-Time Publish to GitHub (From This Machine)

```bash
cd C:\Users\JeremyWilliams\.gemini\antigravity\scratch\dts2-agy-plugin
git remote add origin https://github.com/Dobeu-tech-eco/dts2-agy-plugin.git
git branch -M main
git push -u origin main
```

Once pushed, any new machine can sync with the one-liner above—no zip files or manual copying required.

# DTS2 New-Device Bootstrap Snippets

## 1. Windows (PowerShell)
```powershell
irm https://raw.githubusercontent.com/Dobeu-tech-eco/dts2-agy-plugin/main/scripts/bootstrap.ps1 | iex
```

## 2. macOS / Linux (Bash)
```bash
curl -fsSL https://raw.githubusercontent.com/Dobeu-tech-eco/dts2-agy-plugin/main/scripts/bootstrap.sh | bash
```

## 3. Zero-Terminal Agent Prompt (paste into Antigravity on a brand-new machine)
> Set up my DTS2 Antigravity plugin from `https://github.com/Dobeu-tech-eco/dts2-agy-plugin`: run `scripts/bootstrap.ps1` (Windows) or `scripts/bootstrap.sh` (macOS/Linux) so it clones into `~/.gemini/config/plugins/dts2`, verify with `agy plugin validate --strict` and `agy plugin list`, and remove any duplicate loose DTS2 skills or rules once verified.

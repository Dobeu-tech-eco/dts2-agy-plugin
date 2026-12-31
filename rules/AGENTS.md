# DTS2 Harness & Dobeu Tech Ecosystem Rules

## 1. Marketplace & Cross-Machine Sync
- **Antigravity Plugin Repo (Auto-Synced):** `https://github.com/Dobeu-tech-eco/dts2-agy-plugin.git`
- **Upstream Claude / Cursor Marketplace Repo:** `https://github.com/Dobeu-tech-eco/dts2-market.git` (Claude Code plugin `dt@dts2` from `Dobeu-tech-eco/dts2-marketplace`).
- **Auto-Sync on Antigravity:** This plugin ships a `SessionStart` hook (`scripts/auto_sync.py`) that fast-forwards the local git clone from GitHub automatically (throttled to every 30 minutes) whenever the plugin is registered via `~/.gemini/config/plugins.json`.
- **Setting up a brand-new machine (zero attachments required):**
  - **Windows (PowerShell):**
    `irm https://raw.githubusercontent.com/Dobeu-tech-eco/dts2-agy-plugin/main/scripts/bootstrap.ps1 | iex`
  - **macOS / Linux:**
    `curl -fsSL https://raw.githubusercontent.com/Dobeu-tech-eco/dts2-agy-plugin/main/scripts/bootstrap.sh | bash`
  - **Snapshot install via CLI:**
    `agy plugin install https://github.com/Dobeu-tech-eco/dts2-agy-plugin`
- Never sync or overwrite `~/.gemini/config/config.json` across machines; it stores machine-local permissions and auth state. Always link custom plugins via `~/.gemini/config/plugins.json` or `agy plugin install`.
- When asked to onboard, install, or sync DTS2 on a new machine, activate the `dts2-onboard` skill.

## 2. Dobeu Tech Ecosystem Standards (`dobeu-tech-eco` & `dobeutech`)
When working in any repository belonging to the Dobeu tech ecosystem:
- **Frontend:** Default to React 19 (Next.js for SSR/full-stack, Vite for SPAs), Tailwind CSS, Radix UI primitives (`dobeu-design-system` when available), and `lucide-react` icons.
- **Backend & Data:** Default to Supabase (`@supabase/supabase-js`, `@supabase/ssr`) and `zod` for schema validation on API boundaries.
- **Testing & Deploy:** Use `vitest` for TS/JS unit tests and Vercel as the primary deployment target.
- **Code Review Guardrails:** Flag deviations from Tailwind/Radix UI, enforce strict TypeScript typing and Zod validation on API boundaries, and verify Supabase SSR best practices in Next.js apps.

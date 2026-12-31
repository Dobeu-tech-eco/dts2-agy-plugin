# DTS2 Harness & Dobeu Tech Ecosystem Rules

## 1. Marketplace & Cross-Machine Sync
- **Antigravity Plugin Repo (Auto-Synced):** `https://github.com/Dobeu-tech-eco/dts2-agy-plugin.git`
- **Upstream Claude / Cursor Marketplace Repo:** `https://github.com/Dobeu-tech-eco/dts2-market.git` (Claude Code plugin `dt@dts2` from `Dobeu-tech-eco/dts2-marketplace`).
- **Auto-Sync on Antigravity:** This plugin ships a `SessionStart` hook (`scripts/auto_sync.py`) that fast-forwards the local git clone from GitHub automatically (throttled to every 30 minutes).
- **Setting up a brand-new machine (zero attachments required):**
  - **Windows (PowerShell):**
    `irm https://raw.githubusercontent.com/Dobeu-tech-eco/dts2-agy-plugin/main/scripts/bootstrap.ps1 | iex`
  - **macOS / Linux:**
    `curl -fsSL https://raw.githubusercontent.com/Dobeu-tech-eco/dts2-agy-plugin/main/scripts/bootstrap.sh | bash`
  - **Snapshot install via CLI:**
    `agy plugin install https://github.com/Dobeu-tech-eco/dts2-agy-plugin`
- Never sync or overwrite `~/.gemini/config/config.json` across machines; it stores machine-local permissions and auth state.
- When asked to onboard, install, or sync DTS2 on a new machine, activate the `dts2-onboard` skill.

## 2. DTS2 Harness Discipline & Guardrails
- **Specialist Agents:** Use the bundled DTS2 subagents (`dts2-lead`, `dts2-builder`, `dts2-reviewer`, `dts2-verifier`, `dts2-scout`, `dts2-auditor`, `dts2-fixer`, `dts2-incident-reviewer`) for structured plan → build → review → verify pipelines.
- **Exclusive File Ownership:** When running parallel builders, assign each builder a disjoint file set; never assign two writers to the same file.
- **Hard Safety Gates:** Never force-push to `main`/`master`, never bypass branch protection (`--admin`), never run destructive database drops/resets, never print or log secret values, and never merge PRs or deploy to production without explicit human approval.
- **Harness State:** Respect `.harness/STOP`, `.harness/end-state.md`, `.harness/lessons.md`, `.harness/config.yaml`, and `do_not_touch` paths in any harness-managed repository.
- **Harness Changes:** Requests that modify the DTS2 harness itself belong in `evolve`, not a product repo task.

## 3. Dobeu Tech Ecosystem Standards (`dobeu-tech-eco` & `dobeutech`)
When working in any repository belonging to the Dobeu tech ecosystem:
- **Frontend:** Default to React 19 (Next.js for SSR/full-stack, Vite for SPAs), Tailwind CSS (avoid vanilla CSS or CSS modules unless strictly necessary), Radix UI primitives (`dobeu-design-system` when available), and `lucide-react` icons.
- **Backend & Data:** Default to Supabase (`@supabase/supabase-js`, `@supabase/ssr`) and `zod` for schema validation on API boundaries.
- **Testing & Deploy:** Use `vitest` for TS/JS unit tests and Vercel as the primary deployment target.
- **Workflow:** Invoke the `composio-workspace-automation` skill for GitHub PR management and Slack notifications when configured.
- **Code Review Guardrails:** Flag deviations from Tailwind/Radix UI, enforce strict TypeScript typing and Zod validation on API boundaries, and verify Supabase SSR best practices in Next.js apps.

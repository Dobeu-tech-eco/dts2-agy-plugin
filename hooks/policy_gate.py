#!/usr/bin/env python3
"""Antigravity PreToolUse policy & merge guard hook (cross-platform Python).

Enforces core DTS2 harness safety guardrails on `run_command` tool calls:
- Hard DENY: force-push to main/master, `gh repo delete`, `--admin` branch
  bypass, catastrophic `rm -rf` on root/home, destructive DB drops/resets.
- ASK: `gh pr merge`, direct push to main/master, secret/env mutations,
  production deploys (`vercel --prod`).
- ALLOW ({}): all other commands.

Emits strict Antigravity PreToolUse protojson on stdout and fails open on error.
"""

from __future__ import annotations

import json
import re
import sys

DENY_PATTERNS: list[tuple[re.Pattern[str], str]] = [
    (
        re.compile(r"\bgit\s+push\b.*(?:\s--force(?:-with-lease)?\b|\s-f\b).*\b(?:main|master)\b", re.I),
        "DTS2 policy gate: force-pushing to main/master is blocked.",
    ),
    (
        re.compile(r"\bgit\s+push\b.*\b(?:main|master)\b.*(?:\s--force(?:-with-lease)?\b|\s-f\b)", re.I),
        "DTS2 policy gate: force-pushing to main/master is blocked.",
    ),
    (
        re.compile(r"\bgh\s+repo\s+delete\b", re.I),
        "DTS2 policy gate: deleting GitHub repositories via CLI is blocked.",
    ),
    (
        re.compile(r"\bgh\s+pr\s+merge\b.*--admin\b", re.I),
        "DTS2 policy gate: bypassing branch protection with --admin is blocked.",
    ),
    (
        re.compile(r"\brm\s+-[a-zA-Z]*r[a-zA-Z]*f[a-zA-Z]*\s+(?:/\s*$|~/?\s*$|\$HOME/?\s*$)", re.I),
        "DTS2 policy gate: recursive delete of root or home directory is blocked.",
    ),
    (
        re.compile(r"\b(?:DROP\s+DATABASE|prisma\s+migrate\s+reset\s+--force|supabase\s+db\s+reset)\b", re.I),
        "DTS2 policy gate: destructive database reset/drop is blocked without manual execution.",
    ),
]

ASK_PATTERNS: list[tuple[re.Pattern[str], str]] = [
    (
        re.compile(r"\bgh\s+pr\s+merge\b", re.I),
        "DTS2 merge guard: merging a pull request requires explicit human approval.",
    ),
    (
        re.compile(r"\bgit\s+push\b(?:\s+\S+)*\s+(?:origin\s+)?(?:main|master)\b", re.I),
        "DTS2 merge guard: pushing directly to main/master requires explicit human approval.",
    ),
    (
        re.compile(r"\b(?:gh\s+secret\s+(?:set|delete|remove)|vercel\s+env\s+(?:add|rm|remove))\b", re.I),
        "DTS2 policy gate: modifying deployment secrets or environment variables requires approval.",
    ),
    (
        re.compile(r"\bvercel\b.*--prod\b", re.I),
        "DTS2 policy gate: deploying directly to production requires explicit human approval.",
    ),
]


def emit(payload: dict) -> None:
    sys.stdout.write(json.dumps(payload))
    sys.stdout.flush()


def main() -> None:
    try:
        raw = sys.stdin.read()
        if not raw.strip():
            emit({})
            return
        data = json.loads(raw)
        tool_call = data.get("toolCall") or {}
        args = tool_call.get("args") or {}
        cmd = str(args.get("CommandLine") or args.get("command") or "")
        if not cmd:
            emit({})
            return

        for pattern, reason in DENY_PATTERNS:
            if pattern.search(cmd):
                emit({"decision": "deny", "reason": reason})
                return

        for pattern, reason in ASK_PATTERNS:
            if pattern.search(cmd):
                emit({"decision": "ask", "reason": reason})
                return
    except Exception:
        pass

    emit({})


if __name__ == "__main__":
    main()

#!/usr/bin/env python3
"""Antigravity SessionStart hook: inject recent .harness/ lessons & open items.

Cross-platform Python replacement for session-lessons.sh. Reads `.harness/lessons.md`,
`.harness/action-items.md`, and `.harness/state.md` from the active workspace (if present)
and injects a concise summary via strict Antigravity protojson.
"""

from __future__ import annotations

import json
import sys
from pathlib import Path

MAX_BULLETS = 5


def emit(payload: dict) -> None:
    sys.stdout.write(json.dumps(payload))
    sys.stdout.flush()


def tail_bullets(path: Path, limit: int = MAX_BULLETS) -> list[str]:
    if not path.is_file():
        return []
    try:
        lines = [
            ln.strip()
            for ln in path.read_text(encoding="utf-8", errors="ignore").splitlines()
            if ln.strip().startswith(("- ", "* "))
        ]
        return lines[-limit:]
    except OSError:
        return []


def main() -> None:
    try:
        raw = sys.stdin.read()
        data = json.loads(raw) if raw.strip() else {}
        candidates: list[Path] = []
        for ws in data.get("workspacePaths") or []:
            if isinstance(ws, str) and ws:
                candidates.append(Path(ws))
        cwd = data.get("cwd")
        if isinstance(cwd, str) and cwd:
            candidates.append(Path(cwd))

        harness_dir: Path | None = None
        for root in candidates:
            hd = root / ".harness"
            if hd.is_dir():
                harness_dir = hd
                break

        if harness_dir is None:
            emit({})
            return

        sections: list[str] = []
        lessons = tail_bullets(harness_dir / "lessons.md")
        if lessons:
            sections.append("Recent .harness/lessons.md:\n" + "\n".join(lessons))

        items = tail_bullets(harness_dir / "action-items.md")
        if items:
            sections.append("Open .harness/action-items.md:\n" + "\n".join(items))

        if sections:
            emit(
                {
                    "injectSteps": [
                        {
                            "systemMessage": {
                                "systemMessage": "DTS2 Harness Context:\n\n" + "\n\n".join(sections)
                            }
                        }
                    ]
                }
            )
            return
    except Exception:
        pass

    emit({})


if __name__ == "__main__":
    main()

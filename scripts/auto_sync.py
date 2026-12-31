#!/usr/bin/env python3
"""SessionStart auto-sync hook for the DTS2 Antigravity plugin.

Safely fast-forwards the plugin's git checkout from GitHub (at most once per
SYNC_INTERVAL_SECONDS) so any machine linked via ~/.gemini/config/plugins.json
stays in sync automatically without manual reinstalls.

Always emits valid Antigravity protojson on stdout and fails open on any error.
"""

from __future__ import annotations

import json
import os
import subprocess
import sys
import time
from pathlib import Path

SYNC_INTERVAL_SECONDS = 1800  # 30 minutes


def emit(payload: dict) -> None:
    sys.stdout.write(json.dumps(payload))
    sys.stdout.flush()


def find_git_root(start: Path) -> Path | None:
    cur = start.resolve()
    for candidate in (cur, *cur.parents):
        if (candidate / ".git").exists():
            return candidate
    return None


def get_stamp_file(git_root: Path) -> Path:
    data_dir = os.environ.get("PLUGIN_DATA")
    if data_dir:
        base = Path(data_dir)
    else:
        base = Path.home() / ".gemini" / "cache" / "dts2-sync"
    base.mkdir(parents=True, exist_ok=True)
    return base / f"last_sync_{abs(hash(str(git_root)))}.txt"


def should_sync(stamp_file: Path) -> bool:
    if not stamp_file.exists():
        return True
    try:
        last = float(stamp_file.read_text(encoding="utf-8").strip())
        return (time.time() - last) >= SYNC_INTERVAL_SECONDS
    except (ValueError, OSError):
        return True


def run_git(git_root: Path, *args: str, timeout: int = 10) -> subprocess.CompletedProcess[str]:
    return subprocess.run(
        ["git", "-C", str(git_root), *args],
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
        text=True,
        timeout=timeout,
        check=False,
    )


def main() -> None:
    # Drain stdin (hook payload) without blocking if empty.
    try:
        if not sys.stdin.isatty():
            sys.stdin.read()
    except Exception:
        pass

    plugin_root = Path(os.environ.get("PLUGIN_ROOT") or Path(__file__).resolve().parent.parent)
    git_root = find_git_root(plugin_root)
    if git_root is None:
        # Installed as a non-git snapshot; nothing to pull.
        emit({})
        return

    stamp_file = get_stamp_file(git_root)
    if not should_sync(stamp_file):
        emit({})
        return

    try:
        before = run_git(git_root, "rev-parse", "HEAD", timeout=5)
        old_sha = before.stdout.strip() if before.returncode == 0 else ""

        pull = run_git(git_root, "pull", "--ff-only", "--quiet", timeout=10)
        try:
            stamp_file.write_text(str(time.time()), encoding="utf-8")
        except OSError:
            pass

        if pull.returncode != 0:
            emit({})
            return

        after = run_git(git_root, "rev-parse", "HEAD", timeout=5)
        new_sha = after.stdout.strip() if after.returncode == 0 else ""

        if old_sha and new_sha and old_sha != new_sha:
            emit(
                {
                    "injectSteps": [
                        {
                            "systemMessage": {
                                "systemMessage": (
                                    f"DTS2 plugin auto-synced from GitHub "
                                    f"({old_sha[:7]} -> {new_sha[:7]})."
                                )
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

#!/usr/bin/env python3
"""PostToolUse hook: format a file right after Claude edits it.

Keeps diffs clean without Claude spending turns on formatting. Each formatter runs only
if it is installed, and the hook always exits 0 so a missing tool never blocks work.
Lint problems are left for `pre-commit` and CI to report.
"""

from __future__ import annotations

import contextlib
import json
import shutil
import subprocess
import sys
from pathlib import Path


def run(cmd: list[str]) -> None:
    if shutil.which(cmd[0]) is None:
        return
    # cmd is built from fixed tool names plus a path Claude just wrote; no shell involved.
    with contextlib.suppress(OSError, subprocess.TimeoutExpired):
        subprocess.run(cmd, check=False, capture_output=True, timeout=25)  # noqa: S603


def main() -> None:
    try:
        payload = json.load(sys.stdin)
    except (json.JSONDecodeError, ValueError):
        sys.exit(0)

    file_path = (payload.get("tool_input") or {}).get("file_path")
    if not file_path:
        sys.exit(0)

    path = Path(file_path)
    if not path.is_file():
        sys.exit(0)

    suffix = path.suffix.lower()
    if suffix == ".py":
        # Prefer the project's pinned ruff via uv; fall back to a global ruff.
        if shutil.which("uv"):
            run(["uv", "run", "--quiet", "ruff", "format", str(path)])
        else:
            run(["ruff", "format", str(path)])
    elif suffix in {".tf", ".tfvars"}:
        run(["terraform", "fmt", str(path)])

    sys.exit(0)


if __name__ == "__main__":
    main()

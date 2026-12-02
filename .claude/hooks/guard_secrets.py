#!/usr/bin/env python3
"""PreToolUse hook: keep secrets out of Claude's context.

Permission rules in settings.json match command prefixes, so a creative command can slip
past them. This hook inspects the full tool input instead and blocks anything that would
read a secret-bearing file or dump credentials. Exit code 2 blocks the call and sends
stderr back to Claude as the reason.

Fails open (exit 0) if the input can't be parsed, so a hook bug never bricks a session.
"""

from __future__ import annotations

import json
import re
import sys

# Files whose contents must never be read by Claude.
SECRET_PATH_PATTERNS = [
    r"(^|[/\\\s'\"])\.env(\.local)?($|[\s'\"/;|&])",  # .env and .env.local (not .env.example)
    r"\.tfstate(\.backup)?\b",
    r"\.auto\.tfvars\b",
    r"(^|[/\\])\.terraform[/\\]",
    r"\.databrickscfg\b",
    r"(^|[/\\~])\.azure[/\\]",
    r"(^|[/\\~])\.ssh[/\\]",
    r"\.pem\b",
    r"\.pfx\b",
]

# Shell commands that print credentials or the environment.
SECRET_COMMAND_PATTERNS = [
    r"^\s*(printenv|env|set|export\s+-p)\s*($|[|;&>])",
    r"\bprintenv\b",
    r"\baz\s+keyvault\s+secret\s+(show|download|list-versions)\b",
    r"\baz\s+account\s+get-access-token\b",
    r"\bdatabricks\s+auth\s+(token|env)\b",
    r"\bdatabricks\s+secrets\s+get-secret\b",
    r"\bterraform\s+(output|state\s+pull|show)\b",
    r"\$\{?\w*(API_KEY|SECRET|TOKEN|PASSWORD|CONNECTION_STRING)\w*",  # expanding a secret var
    r"\bos\.environ\b|\bos\.getenv\b|\bprocess\.env\b",  # inline scripts dumping env
    r"\bcurl\b.*\s-v\b",
    r"/proc/[^/\s]+/environ",
]


def block(reason: str) -> None:
    print(
        f"Blocked by guard_secrets hook: {reason}. "
        "Secrets must stay out of the session. Use scripts/fetch.py for API calls, "
        "and ask the user if you genuinely need something from this file.",
        file=sys.stderr,
    )
    sys.exit(2)


def check_path(path: str) -> None:
    for pattern in SECRET_PATH_PATTERNS:
        if re.search(pattern, path):
            block(f"'{path}' looks like a secret-bearing file")


def check_command(command: str) -> None:
    for pattern in SECRET_COMMAND_PATTERNS:
        if re.search(pattern, command, flags=re.IGNORECASE | re.MULTILINE):
            block("command could print credentials or environment variables")
    for pattern in SECRET_PATH_PATTERNS:
        if re.search(pattern, command):
            block("command touches a secret-bearing file")


def main() -> None:
    try:
        payload = json.load(sys.stdin)
    except (json.JSONDecodeError, ValueError):
        sys.exit(0)

    tool = payload.get("tool_name", "")
    tool_input = payload.get("tool_input") or {}

    if tool == "Bash":
        check_command(str(tool_input.get("command", "")))
    elif tool in {"Read", "Edit", "Write"}:
        check_path(str(tool_input.get("file_path", "")))
    elif tool in {"Grep", "Glob"}:
        check_path(str(tool_input.get("path", "")))
        check_path(str(tool_input.get("pattern", "")) if tool == "Glob" else "")
        check_path(str(tool_input.get("glob", "")))

    sys.exit(0)


if __name__ == "__main__":
    main()

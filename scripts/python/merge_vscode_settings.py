#!/usr/bin/env python3
"""Merge the managed approval policy into VS Code settings files."""

from __future__ import annotations

import json
import os
import pathlib
import sys
import tempfile
from typing import Any

POLICY: dict[str, Any] = {
    "chat.defaultConfiguration": {
        "approvals": "manual",
    },
    "chat.tools.eligibleForAutoApproval": [
        "create_pull_request",
        "github-pull-request_create_pull_request",
        "GitKraken-pull_request_create",
    ],
    "chat.tools.global.autoApprove": False,
    "chat.tools.terminal.enableAutoApprove": True,
    "chat.tools.terminal.ignoreDefaultAutoApproveRules": True,
    "chat.notifyWindowOnConfirmation": "always",
    "githubPullRequests.experimental.chat": False,
    "githubPullRequests.codingAgent.enabled": False,
    "githubPullRequests.codingAgent.autoCommitAndPush": False,
    "githubPullRequests.codingAgent.promptForConfirmation": True,
}

TERMINAL_RULES = {
    r"/(^|\s)(?:[^\s]*/)?gh(?=\s|$)/": {
        "approve": False,
        "matchCommandLine": True,
    },
    r"/\b(?:curl|wget)\b[^\n]*(?:api\.github\.com|github\.com/api)/": {
        "approve": False,
        "matchCommandLine": True,
    },
}


def merge_settings(settings: object) -> dict[str, Any]:
    """Return settings with the approval policy applied, preserving unrelated data."""
    if not isinstance(settings, dict):
        raise ValueError("VS Code settings must be a JSON object")
    merged = settings

    current = merged.setdefault("chat.defaultConfiguration", {})
    if not isinstance(current, dict):
        raise ValueError("chat.defaultConfiguration must be an object")
    current.update(POLICY["chat.defaultConfiguration"])

    for key, value in POLICY.items():
        if key != "chat.defaultConfiguration":
            merged[key] = value

    rules = merged.setdefault("chat.tools.terminal.autoApprove", {})
    if not isinstance(rules, dict):
        raise ValueError("chat.tools.terminal.autoApprove must be an object")
    rules.update(TERMINAL_RULES)
    return merged


def merge_file(candidate: str | pathlib.Path) -> None:
    path = pathlib.Path(candidate)
    if path.exists():
        with path.open(encoding="utf-8") as stream:
            settings = json.load(stream)
    else:
        settings = {}

    merged = merge_settings(settings)
    path.parent.mkdir(parents=True, exist_ok=True)
    fd, temporary = tempfile.mkstemp(prefix=f".{path.name}.", dir=path.parent)
    try:
        with os.fdopen(fd, "w", encoding="utf-8") as stream:
            json.dump(merged, stream, indent=2, sort_keys=True)
            stream.write("\n")
        os.replace(temporary, path)
    except BaseException:
        os.unlink(temporary)
        raise
    print(f"Updated AI approval policy in {path}")


def main() -> int:
    for candidate in sys.argv[1:]:
        merge_file(candidate)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

#!/usr/bin/env python3
"""Render the chezmoi source for every fixture in tests/fixtures.

Each fixture is a chezmoi config (its [data] section stands in for the answers
`chezmoi init` would record). The rendered targets and scripts land in
.cache/tests/<fixture>/, with the shell files listed in shell-files.txt so
tests/lint.sh can shellcheck what chezmoi would actually run. A template error
in any fixture fails the task.
"""

from __future__ import annotations

import json
import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
FIXTURES = ROOT / "tests" / "fixtures"
OUT = ROOT / ".cache" / "tests"
SHELLS = ("sh", "bash", "dash")


def is_shell(text: str) -> bool:
    first = text.split("\n", 1)[0]
    if not first.startswith("#!"):
        return False
    words = first[2:].split()
    if words and words[0].endswith("/env"):
        words = [w for w in words[1:] if not w.startswith("-")]
    return bool(words) and Path(words[0]).name in SHELLS


def render(fixture: Path) -> int:
    out = OUT / fixture.stem
    shutil.rmtree(out, ignore_errors=True)
    out.mkdir(parents=True)
    with tempfile.TemporaryDirectory() as tmp:
        home = Path(tmp) / "home"
        home.mkdir()
        env = {**os.environ, "HOME": str(home)}
        cmd = [
            "chezmoi", "dump",
            "--source", str(ROOT / "home"),
            "--config", str(fixture), "--config-format", "toml",
            "--destination", str(home),
            "--cache", str(Path(tmp) / "cache"),
            "--persistent-state", str(Path(tmp) / "state.boltdb"),
            "--exclude", "externals",
            "--format", "json",
        ]
        proc = subprocess.run(cmd, env=env, capture_output=True, text=True)
    stderr = "\n".join(
        line for line in proc.stderr.splitlines()
        if "config file template has changed" not in line
    )
    if proc.returncode != 0:
        print(f"render {fixture.stem}: FAILED\n{stderr}", file=sys.stderr)
        return 1
    if stderr:
        print(stderr, file=sys.stderr)

    shell_files = []
    for target, entry in json.loads(proc.stdout).items():
        kind = entry.get("type")
        if kind not in ("file", "script"):
            continue
        rel = Path(".chezmoiscripts", target) if kind == "script" else Path(target)
        path = out / rel
        path.parent.mkdir(parents=True, exist_ok=True)
        contents = entry.get("contents", "")
        path.write_text(contents)
        if (kind == "script" or entry.get("perm", 0) & 0o111) and is_shell(contents):
            shell_files.append(str(rel))
    (out / "shell-files.txt").write_text("".join(f"{f}\n" for f in sorted(shell_files)))
    print(f"render {fixture.stem}: {len(shell_files)} shell files")
    return 0


def main() -> int:
    fixtures = sorted(FIXTURES.glob("*.toml"))
    if not fixtures:
        print(f"no fixtures in {FIXTURES}", file=sys.stderr)
        return 1
    return max(render(f) for f in fixtures)


if __name__ == "__main__":
    sys.exit(main())

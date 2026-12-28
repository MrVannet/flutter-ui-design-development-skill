#!/usr/bin/env python3
"""Run Flutter checks for an explicitly selected project."""
import argparse
from pathlib import Path
import shutil
import subprocess

def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("project", type=Path)
    args = p.parse_args()
    root = args.project.resolve()
    if not (root / "pubspec.yaml").is_file():
        p.error("Expected a Flutter project with pubspec.yaml")
    if not shutil.which("flutter") or not shutil.which("dart"):
        print("NOT RUN: Flutter and Dart SDK executables are required.")
        return 2
    commands = [
        ["flutter", "pub", "get"],
        ["dart", "format", "--output=none", "--set-exit-if-changed", "lib", "test"],
        ["flutter", "analyze"],
        ["flutter", "test"],
    ]
    failed = False
    for index, cmd in enumerate(commands):
        print("+", " ".join(cmd), flush=True)
        code = subprocess.run(cmd, cwd=root).returncode
        print(f"Exit {code}", flush=True)
        failed |= code != 0
        if index == 0 and code:
            print("Remaining checks NOT RUN: package resolution failed.")
            break
    return int(failed)

if __name__ == "__main__":
    raise SystemExit(main())

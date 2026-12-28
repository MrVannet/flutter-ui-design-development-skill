#!/usr/bin/env python3
"""Analyze the Dart examples in the reference guides, using a temporary demo."""
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]
MATERIAL = "import 'package:flutter/material.dart';"

def snippets(references):
    """Yield (file name, source) for each fenced Dart block."""
    for guide in sorted(references.glob("*.md")):
        text = guide.read_text(encoding="utf-8")
        stem = re.sub(r"\W", "_", guide.stem)
        for match in re.finditer(r"^```dart\n(.*?)^```", text, re.M | re.S):
            fence = text.count("\n", 0, match.start()) + 1
            # The import takes the fence's line, so analyzer line numbers
            # match the guide.
            source = "\n" * (fence - 1) + MATERIAL + "\n" + match[1]
            yield f"guide_{stem}_line_{fence}.dart", source

def main():
    found = list(snippets(ROOT / "references"))
    if not found:
        print("FAIL: no Dart examples found.")
        return 1
    if not shutil.which("flutter"):
        print("NOT RUN: Flutter SDK executable is required.")
        return 2
    with tempfile.TemporaryDirectory() as tmp:
        project = Path(tmp).resolve() / "demo"
        create = [sys.executable, str(ROOT / "scripts/materialize_demo.py"), str(project)]
        if subprocess.run(create).returncode:
            return 1
        if subprocess.run(["flutter", "pub", "get"], cwd=project).returncode:
            print("Examples NOT RUN: package resolution failed.")
            return 1
        names = [f"lib/{name}" for name, _ in found]
        for name, (_, source) in zip(names, found):
            (project / name).write_text(source, encoding="utf-8")
        code = subprocess.run(["flutter", "analyze", *names], cwd=project).returncode
    print(f"Guide examples: {'FAIL' if code else 'PASS'}; {len(found)} analyzed.")
    return int(code != 0)

if __name__ == "__main__":
    raise SystemExit(main())

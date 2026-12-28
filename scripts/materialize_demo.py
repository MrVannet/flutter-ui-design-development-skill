#!/usr/bin/env python3
"""Create the standalone demo app in an absent folder: demo + design system."""
import argparse
from pathlib import Path
import shutil
import sys

from generate_design_system import template

DEMO = Path(__file__).resolve().parents[1] / "assets/demo"
GENERATED = {".dart_tool", "build", ".idea", ".DS_Store", "pubspec.lock"}

def sources():
    """Map each demo path to its source file; the design system is not duplicated."""
    files = {}
    for src in sorted(DEMO.rglob("*")):
        rel = src.relative_to(DEMO)
        if src.is_file() and not set(rel.parts) & GENERATED:
            files[rel] = src
    files.update(template("tapform"))
    return files

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path)
    parser.add_argument("--dry-run", action="store_true")
    args = parser.parse_args()
    dest = args.output.absolute()
    if dest.exists() or dest.is_symlink():
        parser.error("Destination already exists; no files changed.")
    if not dest.parent.is_dir():
        parser.error("Destination parent must exist.")
    if DEMO.parents[1] in dest.resolve().parents:
        parser.error("Destination cannot be inside the skill.")
    if args.dry_run:
        for rel in sources():
            print(dest / rel)
        return 0
    try:
        dest.mkdir()
        for rel, src in sources().items():
            (dest / rel).parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(src, dest / rel)
    except OSError as exc:
        print(f"Copy incomplete: {exc}; inspect {dest}", file=sys.stderr)
        return 1
    print(f"Created source demo at {dest}")
    return 0

if __name__ == "__main__":
    raise SystemExit(main())

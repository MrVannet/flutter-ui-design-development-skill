#!/usr/bin/env python3
"""Copy the design-system template into an existing Flutter app, without overwrites.

Two component sets share one base:
  tapform  buttons and fields from the tapform_widget_components package
  builtin  self-contained DsButton and DsTextField, no third-party package
The default, auto, uses tapform only if the app already depends on it.
"""
import argparse
import re
import shutil
import sys
from pathlib import Path

ASSETS = Path(__file__).resolve().parents[1] / "assets/design_system"
PACKAGE = "tapform_widget_components"
SETS = ("tapform", "builtin")

def has_package(project):
    """True if the pubspec lists the package under dependencies."""
    text = (Path(project) / "pubspec.yaml").read_text(encoding="utf-8")
    block = re.search(r"^dependencies:[^\n]*\n((?:[ \t#][^\n]*\n|\r?\n)*)", text + "\n", re.M)
    return bool(block and re.search(rf"^[ \t]+['\"]?{PACKAGE}['\"]?[ \t]*:", block[1], re.M))

def template(components):
    """Map each destination path to its source file."""
    return {
        src.relative_to(root): src
        for root in (ASSETS / "base", ASSETS / components)
        for src in sorted(root.rglob("*.dart"))
    }

def plan(project, components="auto"):
    project = Path(project).resolve()
    if not (project / "pubspec.yaml").is_file():
        raise ValueError("Expected an existing Flutter project with pubspec.yaml")
    installed = has_package(project)
    if components == "auto":
        components = "tapform" if installed else "builtin"
    if components == "tapform" and not installed:
        raise ValueError(f"{PACKAGE} is not in the app's dependencies. With the "
                         f"owner's approval run: flutter pub add {PACKAGE}")
    files = []
    for rel, src in template(components).items():
        dst = project / rel
        # Refuse symlinks, so nothing is written outside the project.
        if any((project / part).is_symlink() for part in (rel, *rel.parents)):
            raise ValueError(f"Symlink not supported: {rel}")
        if dst.exists():
            same = dst.is_file() and dst.read_bytes() == src.read_bytes()
            action = "unchanged" if same else "conflict"
        elif any(node.exists() and not node.is_dir() for node in dst.parents):
            action = "conflict"
        else:
            action = "create"
        files.append((src, dst, action))
    return components, files

def generate(project, components="auto", apply=False):
    root = Path(project).resolve()
    components, files = plan(root, components)
    print(f"Components: {components}")
    for _, dst, action in files:
        print(f"{action}: {dst.relative_to(root)}")
    if any(action == "conflict" for *_, action in files):
        print("Aborted: existing content differs; merge manually.")
        return 2
    if not apply:
        print("Dry run only. Add --apply to create the planned files.")
        return 0
    created = []
    try:
        for src, dst, action in files:
            if action == "create":
                dst.parent.mkdir(parents=True, exist_ok=True)
                with dst.open("xb") as out:
                    created.append(dst)
                    with src.open("rb") as inp:
                        shutil.copyfileobj(inp, out)
    except OSError:
        for path in reversed(created):
            path.unlink(missing_ok=True)
        raise
    print(f"Created {len(created)} files; existing identical files kept.")
    return 0

def main():
    parser = argparse.ArgumentParser(
        description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--project", type=Path, required=True)
    parser.add_argument("--components", choices=("auto", *SETS), default="auto")
    parser.add_argument("--apply", action="store_true")
    args = parser.parse_args()
    try:
        return generate(args.project, args.components, args.apply)
    except (ValueError, OSError) as exc:
        print(f"Error: {exc}", file=sys.stderr)
        return 2

if __name__ == "__main__":
    sys.exit(main())

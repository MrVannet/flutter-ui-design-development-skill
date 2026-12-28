#!/usr/bin/env python3
"""Static checks of this skill, or with --project of an installed design system.

Not a Dart compiler: it checks files, frontmatter, links and relative imports.
"""
import argparse
import ast
from pathlib import Path
import re
import sys

from generate_design_system import SETS, template
from materialize_demo import sources

ROOT = Path(__file__).resolve().parents[1]
NAME = "flutter-ui-design-development"
DIRECTIVE = re.compile(r"^\s*(?:import|export)\s+['\"]([^'\"]+)['\"]", re.M)

def imports(files, package=None):
    """Check relative (and own-package) imports among {relative path: source}."""
    known = {Path(rel).as_posix() for rel in files}
    errors = []
    for rel, src in files.items():
        for target in DIRECTIVE.findall(Path(src).read_text(encoding="utf-8")):
            if package and target.startswith(f"package:{package}/"):
                path = "lib/" + target.split("/", 1)[1]
            elif ":" in target:
                continue
            else:
                parts = list(Path(rel).parent.parts)
                for part in target.split("/"):
                    if part == "..":
                        parts = parts[:-1]
                    elif part != ".":
                        parts.append(part)
                path = "/".join(parts)
            if path not in known:
                errors.append(f"{rel}: unresolved import {target}")
    return errors

def check_skill():
    errors = []
    skill = (ROOT / "SKILL.md").read_text(encoding="utf-8")
    front = skill.split("\n---\n", 1)[0]
    if not front.startswith(f"---\nname: {NAME}\ndescription: "):
        errors.append("Invalid SKILL.md name or description")
    description = re.search(r"^description: (.*)$", front, re.M)
    if description and len(description[1]) > 1024:
        errors.append("Description is longer than 1024 characters")
    version = re.search(r'^  version: "(\d+\.\d+\.\d+)"$', front, re.M)
    if not version:
        errors.append("Version missing from frontmatter")
    else:
        for name in ("README.md", "VALIDATION.md"):
            if version[1] not in (ROOT / name).read_text(encoding="utf-8"):
                errors.append(f"{name} version differs from SKILL.md")
    refs = sorted((ROOT / "references").glob("*.md"))
    for ref in refs:
        if f"references/{ref.name}" not in skill:
            errors.append(f"Reference not linked from SKILL.md: {ref.name}")
    for md in [ROOT / "SKILL.md", ROOT / "README.md", ROOT / "VALIDATION.md", *refs]:
        for target in re.findall(r"\]\(([^)]+)\)", md.read_text(encoding="utf-8")):
            path, _, anchor = target.partition("#")
            if "://" in target:
                continue
            linked = md.parent / path if path else md
            if not linked.exists():
                errors.append(f"Broken link: {md.name}: {target}")
            elif anchor:
                heads = re.findall(r"^#+ (.+)$", linked.read_text(encoding="utf-8"), re.M)
                slugs = {re.sub(r"[^\w\- ]", "", h.lower()).replace(" ", "-") for h in heads}
                if anchor not in slugs:
                    errors.append(f"Broken anchor: {md.name}: {target}")
    for components in SETS:
        errors += [f"{components}: {e}" for e in imports(template(components))]
    demo = {rel: src for rel, src in sources().items() if src.suffix == ".dart"}
    errors += [f"demo: {e}" for e in imports(demo, "flutter_ui_demo")]
    for script in [*(ROOT / "scripts").glob("*.py"), *(ROOT / "tests").glob("*.py")]:
        try:
            ast.parse(script.read_text(encoding="utf-8"), filename=str(script))
        except SyntaxError as exc:
            errors.append(str(exc))
    print(f"Checked {len(refs)} references and {len(demo)} demo Dart files.")
    return errors

def check_project(project):
    project = Path(project).resolve()
    if not (project / "lib/core/design_system/design_system.dart").is_file():
        return ["lib/core/design_system/design_system.dart not found"]
    files = {p.relative_to(project): p for top in ("lib", "test")
             for p in (project / top).rglob("*.dart")}
    # Everything in the app may be a target, but only these files are checked.
    ours = ("lib/core/design_system", "lib/design_system_preview", "test/design_system")
    errors = [e for e in imports(files) if e.startswith(ours)]
    print(f"Checked the design system in {project}.")
    return errors

def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--project", type=Path)
    args = parser.parse_args(argv)
    errors = check_project(args.project) if args.project else check_skill()
    for error in errors:
        print("ERROR:", error)
    print("FAIL" if errors else "PASS (static checks only)")
    return int(bool(errors))

if __name__ == "__main__":
    sys.exit(main())

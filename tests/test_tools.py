"""Host-side regression tests: python3 -m unittest discover -s tests"""
import contextlib
import io
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.dont_write_bytecode = True
sys.path.insert(0, str(ROOT / "scripts"))
import generate_design_system as generator
import validate_skill
from validate_snippets import snippets

PLAIN = "name: demo\ndependencies:\n  flutter:\n    sdk: flutter\n"
WITH_PACKAGE = PLAIN + "\n  tapform_widget_components: ^0.0.1\n"

def run(script, *args):
    return subprocess.run([sys.executable, "-B", str(ROOT / "scripts" / script), *map(str, args)],
                          text=True, capture_output=True)

def quiet(function, *args, **kwargs):
    with contextlib.redirect_stdout(io.StringIO()):
        return function(*args, **kwargs)

class Temp(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.dir = Path(temp.name).resolve()

class GeneratorTests(Temp):
    def pubspec(self, text):
        (self.dir / "pubspec.yaml").write_text(text)

    def test_auto_follows_the_dependency(self):
        for text, expected in (
            (PLAIN, "builtin"), (WITH_PACKAGE, "tapform"),
            (PLAIN + '  "tapform_widget_components": any\n', "tapform"),
            (PLAIN + "dev_dependencies:\n  tapform_widget_components: any\n", "builtin"),
            (PLAIN + "  # tapform_widget_components: ^0.0.1\n", "builtin"),
        ):
            self.pubspec(text)
            self.assertEqual(generator.plan(self.dir)[0], expected, text)

    def test_tapform_needs_the_dependency(self):
        self.pubspec(PLAIN)
        with self.assertRaisesRegex(ValueError, "flutter pub add"):
            generator.plan(self.dir, "tapform")
        self.assertEqual((self.dir / "pubspec.yaml").read_text(), PLAIN)

    def test_dry_run_is_read_only(self):
        self.pubspec(PLAIN)
        self.assertEqual(quiet(generator.generate, self.dir), 0)
        self.assertFalse((self.dir / "lib").exists())

    def test_apply_is_idempotent_and_valid(self):
        self.pubspec(WITH_PACKAGE)
        for components in generator.SETS:
            with self.subTest(components):
                shutil.rmtree(self.dir / "lib", ignore_errors=True)
                shutil.rmtree(self.dir / "test", ignore_errors=True)
                for _ in range(2):
                    self.assertEqual(quiet(generator.generate, self.dir, components, True), 0)
                for rel, src in generator.template(components).items():
                    self.assertEqual((self.dir / rel).read_bytes(), src.read_bytes())
                self.assertEqual(quiet(validate_skill.main, ["--project", str(self.dir)]), 0)

    def test_one_component_family_per_app(self):
        tapform, builtin = map(generator.template, generator.SETS)
        self.assertFalse([p for p in tapform if "ds_button" in p.name or "ds_text_field" in p.name])
        self.assertFalse([p for p in builtin if "tapform" in p.name])

    def test_conflict_aborts_without_partial_writes(self):
        self.pubspec(PLAIN)
        target = self.dir / "lib/design_system_preview.dart"
        target.parent.mkdir()
        target.write_text("custom")
        self.assertEqual(quiet(generator.generate, self.dir, apply=True), 2)
        self.assertEqual(target.read_text(), "custom")
        self.assertFalse((self.dir / "lib/core").exists())

    def test_missing_pubspec(self):
        with self.assertRaises(ValueError):
            generator.plan(self.dir)

    def test_symlink_refused(self):
        self.pubspec(PLAIN)
        with tempfile.TemporaryDirectory() as outside:
            (self.dir / "lib").symlink_to(outside, target_is_directory=True)
            with self.assertRaises(ValueError):
                quiet(generator.generate, self.dir, apply=True)
            self.assertEqual(list(Path(outside).iterdir()), [])

    def test_missing_import_detected(self):
        self.pubspec(PLAIN)
        quiet(generator.generate, self.dir, apply=True)
        (self.dir / "lib/core/design_system/design_system.dart").write_text("export 'gone.dart';\n")
        self.assertEqual(quiet(validate_skill.main, ["--project", str(self.dir)]), 1)

class DemoTests(Temp):
    def test_dry_run_and_copy(self):
        dest = self.dir / "demo"
        dry = run("materialize_demo.py", dest, "--dry-run")
        self.assertEqual(dry.returncode, 0, dry.stderr)
        self.assertFalse(dest.exists())
        self.assertEqual(run("materialize_demo.py", dest).returncode, 0)
        self.assertEqual({str(p) for p in dest.rglob("*") if p.is_file()}, set(dry.stdout.splitlines()))
        self.assertTrue((dest / "lib/core/design_system/themes/ds_tapform_theme.dart").is_file())

    def test_existing_destination_untouched(self):
        (self.dir / "keep").write_text("x")
        self.assertNotEqual(run("materialize_demo.py", self.dir).returncode, 0)
        self.assertEqual([p.name for p in self.dir.iterdir()], ["keep"])

    def test_missing_parent(self):
        dest = self.dir / "missing/demo"
        self.assertNotEqual(run("materialize_demo.py", dest).returncode, 0)
        self.assertFalse(dest.parent.exists())

class MigrationScanTests(Temp):
    def test_scan_finds_hardcoded_values(self):
        guide = (ROOT / "references/migration.md").read_text(encoding="utf-8")
        script = re.search(r"^```bash\n(.*?)^```", guide, re.M | re.S)[1]
        hits = ["EdgeInsets.all(16)", "EdgeInsetsDirectional.only(start: 16)",
                "SizedBox(height: 8)", "SizedBox.square(dimension: 20)",
                "BorderRadius.circular(12)", "BorderRadiusDirectional.circular(12)",
                "Duration(milliseconds: 200)", "Duration(seconds: 1)",
                "Color(0xFF2563EB)", "TextStyle(fontSize: 14)"]
        misses = ["EdgeInsetsDirectional.all(tokens.spaceM)", "SizedBox(height: tokens.spaceS)",
                  "BorderRadius.circular(tokens.radius)", "DsStatusColors.of(context)"]
        (self.dir / "lib").mkdir()
        (self.dir / "lib/a.dart").write_text("\n".join(hits + misses) + "\n")
        out = subprocess.run(["bash", "-c", script], cwd=self.dir, text=True, capture_output=True)
        self.assertEqual(out.stderr, "")
        found = {int(line.split(":")[1]) for line in out.stdout.splitlines()}
        self.assertEqual(found, set(range(1, len(hits) + 1)))

class ValidatorTests(Temp):
    def test_skill_is_valid(self):
        result = run("validate_skill.py")
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)

    def test_snippet_lines_match_guide(self):
        (self.dir / "a-b.md").write_text("# A\n\n```dart\nclass A {}\n```\n```sh\nls\n```\n")
        [(name, source)] = snippets(self.dir)
        self.assertEqual(name, "guide_a_b_line_3.dart")
        self.assertEqual(source.splitlines()[3], "class A {}")

    def test_invalid_flutter_project(self):
        self.assertNotEqual(run("validate_flutter.py", self.dir).returncode, 0)

if __name__ == "__main__":
    unittest.main()

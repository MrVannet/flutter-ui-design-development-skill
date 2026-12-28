# Flutter UI Design & Development Agent Skill

**Version:** 1.0.0 · **Author:** VANNET

One skill for Flutter design systems and the screens built on them. It combines `flutter-design-system` 1.2.0 and `flutter-ui-development` 1.2.0, and adds [`tapform_widget_components`](https://pub.dev/packages/tapform_widget_components) as the recommended, optional button and field library.

## Install
Copy this folder to `~/.claude/skills/` (personal) or `.claude/skills/` (project) for Claude Code, or to your agent's skills folder. Invoke it with `/flutter-ui-design-development` in Claude Code or `$flutter-ui-design-development` in Codex.

Don't install it next to the two original skills: they answer the same requests, so the agent may load the wrong one. It works alongside `flutter-project-structure`.

Example prompts:
- Bootstrap a design system for my app with brand color #0F766E and a Khmer font.
- Redesign my home screen. Preserve routes, BLoC state and widget keys.
- Build a registration form with phone, OTP and date of birth.
- Audit the checkout screen for keyboard overflow, accessibility and error states. Don't change files.
- Replace hardcoded colors in the login feature with theme roles.

## Add the design system to an app
Needs Python 3.9+. Recommended baseline: Flutter 3.27 / Dart 3.6. Run from this folder:

```sh
(cd /path/to/app && flutter pub add tapform_widget_components)      # optional
python3 scripts/generate_design_system.py --project /path/to/app    # dry run
python3 scripts/generate_design_system.py --project /path/to/app --apply
```

| Set | Buttons and fields | Chosen when |
|---|---|---|
| `tapform` | `Tapform*` from the package | the app depends on the package |
| `builtin` | `DsButton`, `DsTextField` | it does not |

Both share the same tokens, themes, cards, feedback, navigation, glass and responsive widgets. Force one with `--components`. Existing files are never overwritten: any conflict stops the whole copy.

```dart
import 'core/design_system/design_system.dart';

MaterialApp(
  theme: AppTheme.light(extensions: [dsTapformTheme()]), // builtin: no extensions
  darkTheme: AppTheme.dark(extensions: [dsTapformTheme()]),
);
```

Preview every component without touching `main.dart`: `flutter run -t lib/design_system_preview.dart`.

## Run the demo
```sh
python3 scripts/materialize_demo.py /path/to/flutter_ui_demo
cd /path/to/flutter_ui_demo
flutter create --platforms=android,ios --project-name flutter_ui_demo .
flutter test
flutter run
```
Never pass `--overwrite` to `flutter create`: it replaces the demo's `lib/main.dart` and tests. The demo needs Dart 3.8+. Its data is in-memory, and a native speaker should review its Khmer text before reuse.

## Folder
```text
SKILL.md      workflow and routing
references/   topic guides
assets/       design_system/{base,tapform,builtin} and demo/
scripts/      generator, demo and validators
tests/        tests for the scripts
```

## Maintain
```sh
python3 scripts/validate_skill.py            # files, links, imports
python3 -m unittest discover -s tests        # scripts
python3 scripts/validate_snippets.py         # analyzes Dart examples in the guides; needs Flutter
```
After changing Dart templates, also generate a `tapform` app, a `builtin` app and the demo, and run `validate_flutter.py` on each. When a new package version comes out, recheck `references/tapform-components.md` and the version in `assets/demo/pubspec.yaml`. Record what you ran in [VALIDATION.md](VALIDATION.md).

## License
MIT. See [LICENSE](LICENSE).

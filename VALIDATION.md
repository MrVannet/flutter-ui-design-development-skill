# Validation — v1.1.2

Last run: 2026-12-28, macOS, Flutter 3.47.5, `tapform_widget_components` 0.0.1, in new temporary apps.

## Passed
| Check | Result |
|---|---|
| `validate_skill.py` | 16 references; all links, anchors and Dart imports resolve |
| Script tests | 16 of 16 |
| `tapform` app | format and analysis clean; 36 of 36 tests |
| `builtin` app | format and analysis clean; 41 of 41 tests |
| `builtin` app limited to Dart 3.6, formatted once | format and analysis clean; 41 of 41 tests (language version only, on Flutter 3.47.5) |
| `builtin` app moved to `tapform` with the migration steps (1-4) | format and analysis clean; 36 of 36 tests |
| Demo app | format and analysis clean; 51 of 51 tests |
| Dart examples in the guides | 9 of 9 analyze cleanly |
| `tapform` and `builtin` previews | web builds compile |

The preview tests cover every page at 320, 700 and 1440 px, 1x and 2x text, light and dark. Other tests cover the keyboard's Next key after a password, long error messages, a long confirmation at 320x480 and a five-item rail at 740x360, the last three at 2x text. For v1.0.0, screenshots of the `tapform` preview (light, dark) and the demo (390 px Khmer, 900 px English) were reviewed with Roboto and the macOS Khmer Sangam font.

On a Galaxy S23 Ultra (Android 17, dark mode), a registration screen built with the `tapform` set was filled in and submitted, with English and Khmer text, field errors, the keyboard and its Next key. This found the keyboard closing in fields with errors; the check was repeated with the fix now in `dsTapformTheme`.

## Not verified
- The recommended Flutter 3.27 / Dart 3.6 minimum, and Flutter versions newer than 3.47.5.
- iOS and desktop builds, and Android beyond the check above.
- TalkBack, VoiceOver, contrast with custom colors or over glass, and performance.
- Bundled Khmer fonts: none ship. The Khmer demo and preview text needs review by a native speaker.
- The skill's instructions with a live agent: triggering, and the migrate and audit workflows on a real app.

No golden baselines are bundled. Glass is a Flutter approximation, not native iOS Liquid Glass.

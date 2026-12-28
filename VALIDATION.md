# Validation — v1.0.0

Last run: 2026-12-28, macOS, Flutter 3.47.5, `tapform_widget_components` 0.0.1, in new temporary apps.

## Passed
| Check | Result |
|---|---|
| `validate_skill.py` | 16 references; all links, anchors and Dart imports resolve |
| Script tests | 15 of 15 |
| `tapform` app | format and analysis clean; 31 of 31 tests |
| `builtin` app | format and analysis clean; 32 of 32 tests |
| Demo app | format and analysis clean; 46 of 46 tests |
| Dart examples in the guides | 9 of 9 analyze cleanly |
| `tapform` preview | web build compiles |

The preview tests cover every page at 320, 700 and 1440 px, 1x and 2x text, light and dark. Screenshots of the `tapform` preview (light, dark) and the demo (390 px Khmer, 900 px English) were also reviewed with Roboto and the macOS Khmer Sangam font.

## Not verified
- The recommended Flutter 3.27 / Dart 3.6 minimum, and Flutter versions newer than 3.47.5.
- Android, iOS and desktop builds, and any real device.
- TalkBack, VoiceOver, contrast with custom colors or over glass, and performance.
- Bundled Khmer fonts: none ship. The Khmer demo text needs review by a native speaker.
- The skill's instructions with a live agent: triggering, and the migrate and audit workflows on a real app.

No golden baselines are bundled. Glass is a Flutter approximation, not native iOS Liquid Glass.

# Testing
1. Record a baseline of `flutter analyze` and existing tests before editing an established project. Report old and new failures separately.
2. Run `dart format --output=none --set-exit-if-changed lib test`, `flutter analyze` and `flutter test`. Format only approved files. Independent checks can run at the same time.
   The templates use the Dart 3.7+ format. If the app's SDK constraint starts below 3.7, the format check fails on them. Once the design system is installed, format only its files: `dart format lib/core/design_system lib/design_system_preview lib/design_system_preview.dart test/design_system`. Only the layout changes, but the generator then reports them as conflicts.
3. Test widgets inside `MaterialApp` with the real theme, extensions and provider boundaries. Cover success, loading, empty, error, retry and disabled actions.
4. Set the surface size and reset it in teardown. Cover compact, medium and expanded widths, 2x text, light and dark, and Khmer. Assert `tester.takeException()` is null.
5. Test semantics: labels, button roles and announcements.
6. Don't `pumpAndSettle` during an endless loading animation; pump fixed frames.
7. Golden tests: pin platform, SDK, fonts, theme and size. Review images, and never auto-approve changes. None are bundled.
8. Use integration tests for navigation and permission flows, without fake credentials.
9. For forms on a real device: submit with errors, tap an invalid field, type, and press Next through every field. The keyboard must stay open.
10. Check TalkBack, VoiceOver, keyboard and performance on real devices. Automated tests do not replace this.

The design system installs its own tests in `test/design_system`. Run them after changing tokens, theme or components. To look at every component: `flutter run -t lib/design_system_preview.dart`.

Report what ran, what failed, and what was not checked: missing SDK, fonts, baselines or devices.

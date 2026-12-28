# Typography
Use `TextTheme` roles, not per-screen font sizes.
- Khmer needs shaping, vertical room and line breaks. `AppTheme` sets line height 1.4 on every role. Avoid tighter `height`, fixed heights and `maxLines: 1` on essential text.
- For predictable Khmer, obtain a licensed family such as Noto Sans Khmer, add its files and license to the app, declare the weights under `flutter: fonts:` and pass the exact name: `AppTheme.light(fontFamily: 'NotoSansKhmer', fontFallback: [...])`. This skill ships no fonts, and system fonts vary by device.
- For the Khmer locale, extend the app's existing localization delegates and `supportedLocales` (`Locale('km')`); don't replace its setup. Translate semantics and control labels too.
- Test at 1x and 2x text with real copy, for example សូមស្វាគមន៍ / ការកំណត់. Widget tests use a placeholder font, so check glyphs on a device or with the real font loaded.
- Never disable system text scaling.

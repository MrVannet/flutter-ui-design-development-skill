import 'package:flutter/widgets.dart';

import 'english.dart';
import 'khmer.dart';

/// Demo translations. In widgets use `context.tr(key)`; in an existing app use
/// that app's localization instead.
abstract final class Language {
  static const supportedLocales = [Locale('en', 'US'), Locale('km', 'KH')];
  static const Map<String, Map<String, String>> keys = {'en': trEN, 'km': trKM};

  /// Falls back to English, then to the key. Replaces `{name}` from [args].
  static String tr(
    String key, {
    required String languageCode,
    Map<String, String> args = const {},
  }) {
    var text = keys[languageCode]?[key] ?? trEN[key] ?? key;
    for (final arg in args.entries) {
      text = text.replaceAll('{${arg.key}}', arg.value);
    }
    return text;
  }
}

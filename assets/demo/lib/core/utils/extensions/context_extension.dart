import 'package:flutter/widgets.dart';

import '../../../localization/language.dart';

extension ContextExtension on BuildContext {
  /// Translation for [key] in this context's locale.
  String tr(String key, {Map<String, String> args = const {}}) => Language.tr(
    key,
    args: args,
    languageCode: Localizations.localeOf(this).languageCode,
  );
}

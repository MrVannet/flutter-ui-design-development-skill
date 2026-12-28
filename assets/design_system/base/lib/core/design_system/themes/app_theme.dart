import 'package:flutter/material.dart';

import '../tokens/ds_status_colors.dart';
import '../tokens/ds_tokens.dart';

/// Light and dark Material 3 themes built from one seed color.
///
/// [DsTokens] and [DsStatusColors] are always installed; pass any other
/// theme extension through `extensions`.
abstract final class AppTheme {
  static ThemeData light({
    Color seed = const Color(0xFF2563EB),
    String? fontFamily,
    List<String>? fontFallback,
    DsTokens tokens = const DsTokens(),
    Iterable<ThemeExtension<dynamic>> extensions = const [],
  }) => _build(
    Brightness.light,
    seed,
    fontFamily,
    fontFallback,
    tokens,
    extensions,
  );
  static ThemeData dark({
    Color seed = const Color(0xFF2563EB),
    String? fontFamily,
    List<String>? fontFallback,
    DsTokens tokens = const DsTokens(),
    Iterable<ThemeExtension<dynamic>> extensions = const [],
  }) => _build(
    Brightness.dark,
    seed,
    fontFamily,
    fontFallback,
    tokens,
    extensions,
  );

  static ThemeData _build(
    Brightness brightness,
    Color seed,
    String? family,
    List<String>? fallback,
    DsTokens tokens,
    Iterable<ThemeExtension<dynamic>> extensions,
  ) {
    final colors = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: brightness,
    );
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: colors,
      fontFamily: family,
      fontFamilyFallback: fallback,
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
    );
    final text = base.textTheme.apply(
      fontFamily: family,
      fontFamilyFallback: fallback,
    );
    // Khmer stacks marks above and below the baseline, so every role needs room.
    TextStyle? roomy(TextStyle? style) => style?.copyWith(height: 1.4);
    final readable = text.copyWith(
      displayLarge: roomy(text.displayLarge),
      displayMedium: roomy(text.displayMedium),
      displaySmall: roomy(text.displaySmall),
      headlineLarge: roomy(text.headlineLarge),
      headlineMedium: roomy(text.headlineMedium),
      headlineSmall: roomy(text.headlineSmall),
      titleLarge: roomy(text.titleLarge),
      titleMedium: roomy(text.titleMedium),
      titleSmall: roomy(text.titleSmall),
      bodyLarge: roomy(text.bodyLarge),
      bodyMedium: roomy(text.bodyMedium),
      bodySmall: roomy(text.bodySmall),
      labelLarge: roomy(text.labelLarge),
      labelMedium: roomy(text.labelMedium),
      labelSmall: roomy(text.labelSmall),
    );
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(tokens.radius),
    );
    final buttonStyle = ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(Size(48, 48)),
      shape: WidgetStatePropertyAll(shape),
      padding: WidgetStatePropertyAll(
        EdgeInsets.symmetric(
          horizontal: tokens.spaceM,
          vertical: tokens.spaceS,
        ),
      ),
    );
    return base.copyWith(
      textTheme: readable,
      extensions: [tokens, DsStatusColors.from(brightness), ...extensions],
      filledButtonTheme: FilledButtonThemeData(style: buttonStyle),
      outlinedButtonTheme: OutlinedButtonThemeData(style: buttonStyle),
      inputDecorationTheme: InputDecorationTheme(
        // The default is one line, which cuts off long or Khmer messages.
        errorMaxLines: 5,
        helperMaxLines: 5,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(tokens.radius),
        ),
        contentPadding: EdgeInsets.all(tokens.spaceM),
      ),
    );
  }
}

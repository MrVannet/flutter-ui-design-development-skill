import 'package:flutter/material.dart';

/// Success and warning roles, which Material's [ColorScheme] does not provide.
@immutable
class DsStatusColors extends ThemeExtension<DsStatusColors> {
  const DsStatusColors({
    required this.successContainer,
    required this.onSuccessContainer,
    required this.warningContainer,
    required this.onWarningContainer,
  });

  factory DsStatusColors.from(Brightness brightness) {
    final success = ColorScheme.fromSeed(
      seedColor: const Color(0xFF2E7D32),
      brightness: brightness,
    );
    final warning = ColorScheme.fromSeed(
      seedColor: const Color(0xFFF9A825),
      brightness: brightness,
    );
    return DsStatusColors(
      successContainer: success.primaryContainer,
      onSuccessContainer: success.onPrimaryContainer,
      warningContainer: warning.primaryContainer,
      onWarningContainer: warning.onPrimaryContainer,
    );
  }

  final Color successContainer,
      onSuccessContainer,
      warningContainer,
      onWarningContainer;

  static DsStatusColors of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<DsStatusColors>() ??
        DsStatusColors.from(theme.brightness);
  }

  @override
  DsStatusColors copyWith({
    Color? successContainer,
    Color? onSuccessContainer,
    Color? warningContainer,
    Color? onWarningContainer,
  }) => DsStatusColors(
    successContainer: successContainer ?? this.successContainer,
    onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
    warningContainer: warningContainer ?? this.warningContainer,
    onWarningContainer: onWarningContainer ?? this.onWarningContainer,
  );

  @override
  DsStatusColors lerp(covariant DsStatusColors? other, double t) {
    if (other == null) return this;
    return DsStatusColors(
      successContainer: Color.lerp(
        successContainer,
        other.successContainer,
        t,
      )!,
      onSuccessContainer: Color.lerp(
        onSuccessContainer,
        other.onSuccessContainer,
        t,
      )!,
      warningContainer: Color.lerp(
        warningContainer,
        other.warningContainer,
        t,
      )!,
      onWarningContainer: Color.lerp(
        onWarningContainer,
        other.onWarningContainer,
        t,
      )!,
    );
  }
}

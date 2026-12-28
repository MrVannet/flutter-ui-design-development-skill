import 'package:flutter/material.dart';

import '../tokens/ds_tokens.dart';

abstract final class DsMotion {
  static Duration duration(BuildContext context, {bool fast = false}) {
    final media = MediaQuery.maybeOf(context);
    if ((media?.disableAnimations ?? false) ||
        (media?.accessibleNavigation ?? false)) {
      return Duration.zero;
    }
    final t = DsTokens.of(context);
    return fast ? t.motionFast : t.motionStandard;
  }

  static Widget fade(
    BuildContext context, {
    required bool visible,
    required Widget child,
  }) => ExcludeSemantics(
    excluding: !visible,
    child: IgnorePointer(
      ignoring: !visible,
      child: AnimatedOpacity(
        opacity: visible ? 1 : 0,
        duration: duration(context),
        child: child,
      ),
    ),
  );
}

class DsAdaptiveSwitch extends StatelessWidget {
  const DsAdaptiveSwitch({
    super.key,
    required this.value,
    required this.onChanged,
  });
  final bool value;
  final ValueChanged<bool>? onChanged;
  @override
  Widget build(BuildContext context) =>
      Switch.adaptive(value: value, onChanged: onChanged);
}

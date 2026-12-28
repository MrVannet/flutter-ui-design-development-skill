import 'package:flutter/material.dart';

import '../../tokens/ds_tokens.dart';
import '../glass/ds_glass.dart';

enum DsButtonVariant { primary, outlined, tonal, pill, gradient }

class DsButton extends StatelessWidget {
  const DsButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = DsButtonVariant.primary,
    this.icon,
    this.loading = false,
    this.loadingLabel = 'Loading',
  });
  final String label, loadingLabel;
  final VoidCallback? onPressed;
  final DsButtonVariant variant;
  final IconData? icon;
  final bool loading;
  @override
  Widget build(BuildContext context) {
    final tokens = DsTokens.of(context);
    final action = loading ? null : onPressed;
    final child = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (loading) ...[
          const ExcludeSemantics(
            child: SizedBox.square(
              dimension: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
          SizedBox(width: tokens.spaceS),
        ] else if (icon != null) ...[
          Icon(icon),
          SizedBox(width: tokens.spaceS),
        ],
        Flexible(
          child: Text(
            loading ? loadingLabel : label,
            semanticsLabel: loading ? '$label, $loadingLabel' : null,
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
    switch (variant) {
      case DsButtonVariant.outlined:
        return OutlinedButton(onPressed: action, child: child);
      case DsButtonVariant.tonal:
        return FilledButton.tonal(onPressed: action, child: child);
      case DsButtonVariant.pill:
        return FilledButton(
          onPressed: action,
          style: FilledButton.styleFrom(shape: const StadiumBorder()),
          child: child,
        );
      case DsButtonVariant.gradient:
        if (action == null) return FilledButton(onPressed: null, child: child);
        final scheme = Theme.of(context).colorScheme;
        final shape = RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.radius),
        );
        return DecoratedBox(
          decoration: ShapeDecoration(
            shape: shape,
            gradient: LinearGradient(
              colors: [
                scheme.primary,
                Color.lerp(scheme.primary, scheme.onPrimary, .12)!,
              ],
            ),
          ),
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.transparent,
              foregroundColor: scheme.onPrimary,
              shape: shape,
            ),
            onPressed: action,
            child: child,
          ),
        );
      case DsButtonVariant.primary:
        return FilledButton(onPressed: action, child: child);
    }
  }
}

class DsIconButton extends StatelessWidget {
  const DsIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    this.onPressed,
  });
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) => IconButton(
    constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
    tooltip: tooltip,
    onPressed: onPressed,
    icon: Icon(icon),
  );
}

class DsQuantityStepper extends StatelessWidget {
  const DsQuantityStepper({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 99,
    this.decreaseLabel = 'Decrease',
    this.increaseLabel = 'Increase',
    this.valueLabel = 'Quantity',
  }) : assert(min <= max),
       assert(value >= min && value <= max);
  final int value, min, max;
  final ValueChanged<int>? onChanged;
  final String decreaseLabel, increaseLabel;

  /// Spoken with the value, such as "Quantity, 3". Pass a translation that
  /// says what is counted.
  final String valueLabel;
  @override
  Widget build(BuildContext context) => Wrap(
    // Wraps instead of overflowing when large text meets a narrow card.
    alignment: WrapAlignment.center,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      DsIconButton(
        icon: Icons.remove,
        tooltip: decreaseLabel,
        onPressed: value > min && onChanged != null
            ? () => onChanged!(value - 1)
            : null,
      ),
      Semantics(
        container: true,
        liveRegion: true,
        label: valueLabel,
        value: '$value',
        child: ExcludeSemantics(
          child: Text('$value', style: Theme.of(context).textTheme.titleMedium),
        ),
      ),
      DsIconButton(
        icon: Icons.add,
        tooltip: increaseLabel,
        onPressed: value < max && onChanged != null
            ? () => onChanged!(value + 1)
            : null,
      ),
    ],
  );
}

class DsGlassButton extends StatelessWidget {
  const DsGlassButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.allowBlur = false,
  });
  final String label;
  final VoidCallback? onPressed;
  final bool allowBlur;
  @override
  Widget build(BuildContext context) => DsGlassSurface(
    allowBlur: allowBlur,
    child: TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
      child: Text(label),
    ),
  );
}

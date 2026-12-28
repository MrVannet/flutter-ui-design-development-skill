import 'dart:ui';

import 'package:flutter/material.dart';

import '../../tokens/ds_tokens.dart';

/// A glass-inspired surface, opaque unless [allowBlur] is true. Enable blur
/// only after checking contrast and raster cost.
class DsGlassSurface extends StatelessWidget {
  const DsGlassSurface({
    super.key,
    required this.child,
    this.allowBlur = false,
    this.sigma = 12,
  }) : assert(sigma >= 0);
  final Widget child;
  final bool allowBlur;
  final double sigma;
  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.maybeOf(context);
    final blur =
        allowBlur &&
        !(media?.accessibleNavigation ?? false) &&
        !(media?.highContrast ?? false);
    final c = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(DsTokens.of(context).radiusLarge);
    final content = DecoratedBox(
      decoration: BoxDecoration(
        color: blur ? c.surface.withAlpha(224) : c.surface,
        border: Border.all(color: c.outline.withAlpha(166)),
        borderRadius: radius,
      ),
      // Ink paints on the nearest Material, so keep one above the fill.
      child: Material(type: MaterialType.transparency, child: child),
    );
    return ClipRRect(
      borderRadius: radius,
      child: blur
          ? BackdropFilter(
              filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
              child: content,
            )
          : content,
    );
  }
}

import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../design_system/design_system.dart';

/// Passes the builder a horizontal [gutter] that centers content up to
/// [maxContentWidth]. Apply it as padding inside the scroll view, so dragging
/// in the side margins still scrolls.
class ResponsiveBody extends StatelessWidget {
  const ResponsiveBody({
    super.key,
    required this.builder,
    this.maxContentWidth = 1120,
    this.minGutter = 16,
  });
  final Widget Function(BuildContext context, DsSize size, double gutter)
  builder;
  final double maxContentWidth;
  final double minGutter;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final gutter = math.max(minGutter, (width - maxContentWidth) / 2);
        return builder(context, DsBreakpoints.classify(width), gutter);
      },
    ),
  );
}

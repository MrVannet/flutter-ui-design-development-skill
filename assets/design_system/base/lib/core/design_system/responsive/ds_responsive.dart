import 'package:flutter/material.dart';

enum DsSize { compact, medium, expanded }

abstract final class DsBreakpoints {
  static const double medium = 600, expanded = 840;
  static DsSize classify(double width) => width < medium
      ? DsSize.compact
      : width < expanded
      ? DsSize.medium
      : DsSize.expanded;
}

class DsResponsive extends StatelessWidget {
  const DsResponsive({
    super.key,
    required this.compact,
    this.medium,
    this.expanded,
  });
  final Widget compact;
  final Widget? medium, expanded;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) =>
        switch (DsBreakpoints.classify(constraints.maxWidth)) {
          DsSize.compact => compact,
          DsSize.medium => medium ?? compact,
          DsSize.expanded => expanded ?? medium ?? compact,
        },
  );
}

class DsContentWidth extends StatelessWidget {
  const DsContentWidth({super.key, required this.child, this.maxWidth = 1120});
  final Widget child;
  final double maxWidth;
  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: child,
    ),
  );
}

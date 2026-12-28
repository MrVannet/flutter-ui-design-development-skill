import 'package:flutter/material.dart';

import '../design_system/design_system.dart';

class MotionSwitcher extends StatelessWidget {
  const MotionSwitcher({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: DsMotion.duration(context, fast: true),
    switchInCurve: Curves.easeOut,
    switchOutCurve: Curves.easeIn,
    // Top-aligned, so panels of different heights don't jump.
    layoutBuilder: (current, previous) => Stack(
      alignment: Alignment.topCenter,
      children: [...previous, if (current != null) current],
    ),
    child: child,
  );
}

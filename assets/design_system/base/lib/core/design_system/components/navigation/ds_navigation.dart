import 'package:flutter/material.dart';

import '../../responsive/ds_responsive.dart';

class DsDestination {
  const DsDestination({required this.label, required this.icon});
  final String label;
  final IconData icon;
}

/// Bottom navigation on compact widths, a rail otherwise.
///
/// Both layouts share one tree shape, and the body slot is keyed, so [body]
/// keeps its state when the width crosses a breakpoint.
class DsNavigation extends StatelessWidget {
  const DsNavigation({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    required this.body,
  });
  final List<DsDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final Widget body;
  @override
  Widget build(BuildContext context) {
    assert(destinations.length >= 2);
    assert(selectedIndex >= 0 && selectedIndex < destinations.length);
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact =
            DsBreakpoints.classify(constraints.maxWidth) == DsSize.compact;
        return Scaffold(
          body: SafeArea(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!compact)
                  _ScrollableRail(
                    child: NavigationRail(
                      selectedIndex: selectedIndex,
                      onDestinationSelected: onSelected,
                      labelType: NavigationRailLabelType.all,
                      destinations: [
                        for (final d in destinations)
                          NavigationRailDestination(
                            icon: Icon(d.icon),
                            label: Text(d.label),
                          ),
                      ],
                    ),
                  ),
                Expanded(
                  key: const ValueKey('ds-navigation-body'),
                  child: body,
                ),
              ],
            ),
          ),
          bottomNavigationBar: compact
              ? NavigationBar(
                  selectedIndex: selectedIndex,
                  onDestinationSelected: onSelected,
                  destinations: [
                    for (final d in destinations)
                      NavigationDestination(icon: Icon(d.icon), label: d.label),
                  ],
                )
              : null,
        );
      },
    );
  }
}

/// Fills the height, and scrolls when the items do not fit, such as with large
/// text on a phone in landscape.
class _ScrollableRail extends StatelessWidget {
  const _ScrollableRail({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => SingleChildScrollView(
      primary: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: constraints.maxHeight),
        child: IntrinsicHeight(child: child),
      ),
    ),
  );
}

import 'package:flutter/material.dart';

import 'core/design_system/design_system.dart';
import 'design_system_preview/component_pages.dart';
import 'design_system_preview/surfaces_page.dart';

void main() => runApp(const DesignSystemPreview());

/// Standalone gallery of every design-system component and its main states.
class DesignSystemPreview extends StatefulWidget {
  const DesignSystemPreview({
    super.key,
    this.initialThemeMode = ThemeMode.system,
  });
  final ThemeMode initialThemeMode;
  @override
  State<DesignSystemPreview> createState() => _DesignSystemPreviewState();
}

class _DesignSystemPreviewState extends State<DesignSystemPreview> {
  late ThemeMode mode = widget.initialThemeMode;
  int page = 0;
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light(extensions: previewExtensions),
    darkTheme: AppTheme.dark(extensions: previewExtensions),
    themeMode: mode,
    home: DsNavigation(
      destinations: const [
        DsDestination(label: 'Actions', icon: Icons.touch_app_outlined),
        DsDestination(label: 'Forms', icon: Icons.edit_outlined),
        DsDestination(label: 'Surfaces', icon: Icons.layers_outlined),
      ],
      selectedIndex: page,
      onSelected: (value) => setState(() => page = value),
      body: Column(
        children: [
          _Header(onThemeChanged: (value) => setState(() => mode = value)),
          Expanded(
            child: IndexedStack(
              index: page,
              children: const [ActionsPage(), FormsPage(), SurfacesPage()],
            ),
          ),
        ],
      ),
    ),
  );
}

class _Header extends StatelessWidget {
  const _Header({required this.onThemeChanged});
  final ValueChanged<ThemeMode> onThemeChanged;
  @override
  Widget build(BuildContext context) {
    final tokens = DsTokens.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: tokens.spaceM,
        vertical: tokens.spaceS,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Design system',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          IconButton(
            icon: Icon(
              dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            ),
            tooltip: dark ? 'Use light theme' : 'Use dark theme',
            onPressed: () =>
                onThemeChanged(dark ? ThemeMode.light : ThemeMode.dark),
          ),
        ],
      ),
    );
  }
}

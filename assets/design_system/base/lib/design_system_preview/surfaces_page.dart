import 'package:flutter/material.dart';

import '../core/design_system/design_system.dart';
import 'preview_layout.dart';

class SurfacesPage extends StatelessWidget {
  const SurfacesPage({super.key});
  @override
  Widget build(BuildContext context) {
    final tokens = DsTokens.of(context);
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return PreviewPage(
      children: [
        PreviewSection(
          title: 'Typography',
          children: [
            Text('សូមស្វាគមន៍ | Headline', style: text.headlineSmall),
            Text('ការកំណត់ | Title', style: text.titleMedium),
            Text('ខ្មែរ និង English | Body', style: text.bodyMedium),
            Text('ស្លាក | Label', style: text.labelLarge),
          ],
        ),
        PreviewSection(
          title: 'Cards',
          children: [
            const DsCard(child: Text('Default card')),
            const DsCard(outlined: true, child: Text('Outlined card')),
            DsCard(onTap: () {}, child: const Text('Tappable card')),
          ],
        ),
        PreviewSection(
          title: 'Feedback',
          children: [
            for (final kind in DsFeedbackKind.values)
              DsFeedback(message: '${kind.name} message', kind: kind),
          ],
        ),
        PreviewSection(
          title: 'Glass',
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(tokens.radiusLarge),
                gradient: LinearGradient(
                  colors: [colors.primaryContainer, colors.tertiaryContainer],
                ),
              ),
              child: Padding(
                padding: EdgeInsets.all(tokens.spaceM),
                child: Column(
                  spacing: tokens.spaceS,
                  children: [
                    DsGlassSurface(
                      child: ListTile(
                        title: const Text('Opaque (default)'),
                        onTap: () {},
                      ),
                    ),
                    DsGlassSurface(
                      allowBlur: true,
                      child: ListTile(title: const Text('Blur'), onTap: () {}),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const PreviewSection(
          title: 'Responsive',
          children: [
            DsResponsive(
              compact: Text('Compact layout'),
              medium: Text('Medium layout'),
              expanded: Text('Expanded layout'),
            ),
          ],
        ),
      ],
    );
  }
}

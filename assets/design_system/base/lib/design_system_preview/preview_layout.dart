import 'package:flutter/material.dart';

import '../core/design_system/design_system.dart';

class PreviewPage extends StatelessWidget {
  const PreviewPage({super.key, required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) {
    final tokens = DsTokens.of(context);
    return DsContentWidth(
      child: ListView.separated(
        padding: EdgeInsets.all(tokens.spaceM),
        itemCount: children.length,
        separatorBuilder: (context, index) => SizedBox(height: tokens.spaceL),
        itemBuilder: (context, index) => children[index],
      ),
    );
  }
}

class PreviewSection extends StatelessWidget {
  const PreviewSection({
    super.key,
    required this.title,
    required this.children,
  });
  final String title;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) {
    final tokens = DsTokens.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        for (final child in children) ...[
          SizedBox(height: tokens.spaceS),
          child,
        ],
      ],
    );
  }
}

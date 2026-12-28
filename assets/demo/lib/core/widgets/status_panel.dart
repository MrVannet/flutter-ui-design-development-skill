import 'package:flutter/material.dart';

import '../design_system/design_system.dart';

class StatusPanel extends StatelessWidget {
  const StatusPanel({
    super.key,
    required this.title,
    required this.message,
    required this.icon,
    this.actionLabel,
    this.onAction,
    this.loading = false,
  });
  final String title, message;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final tokens = DsTokens.of(context);
    return Padding(
      padding: EdgeInsets.all(tokens.spaceL),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (loading)
            const CircularProgressIndicator()
          else
            ExcludeSemantics(child: Icon(icon, size: 40)),
          SizedBox(height: tokens.spaceM),
          Semantics(
            container: true,
            liveRegion: true,
            header: true,
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          SizedBox(height: tokens.spaceS),
          Text(message, textAlign: TextAlign.center),
          if (actionLabel != null && onAction != null) ...[
            SizedBox(height: tokens.spaceM),
            TapformButton.primary(label: actionLabel!, onPressed: onAction),
          ],
        ],
      ),
    );
  }
}

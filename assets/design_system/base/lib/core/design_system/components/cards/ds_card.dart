import 'package:flutter/material.dart';

import '../../tokens/ds_tokens.dart';

/// A themed card. With [onTap] it is announced as one button, so do not put
/// other buttons inside a tappable card.
class DsCard extends StatelessWidget {
  const DsCard({
    super.key,
    required this.child,
    this.onTap,
    this.outlined = false,
  });
  final Widget child;
  final VoidCallback? onTap;
  final bool outlined;
  @override
  Widget build(BuildContext context) {
    final t = DsTokens.of(context);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(t.radiusLarge),
      side: outlined
          ? BorderSide(color: Theme.of(context).colorScheme.outline)
          : BorderSide.none,
    );
    final content = Padding(padding: EdgeInsets.all(t.spaceM), child: child);
    final card = Card(
      shape: shape,
      elevation: outlined ? 0 : null,
      clipBehavior: Clip.antiAlias,
      child: onTap == null ? content : InkWell(onTap: onTap, child: content),
    );
    if (onTap == null) return card;
    return MergeSemantics(child: Semantics(button: true, child: card));
  }
}

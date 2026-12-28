import 'package:flutter/material.dart';

import '../../tokens/ds_status_colors.dart';
import '../../tokens/ds_tokens.dart';

enum DsFeedbackKind { info, success, warning, error }

class DsFeedback extends StatelessWidget {
  const DsFeedback({
    super.key,
    required this.message,
    this.kind = DsFeedbackKind.info,
    this.kindLabel,
  });
  final String message;
  final DsFeedbackKind kind;

  /// Spoken before [message]. Pass a translation; defaults to English.
  final String? kindLabel;
  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final status = DsStatusColors.of(context);
    final t = DsTokens.of(context);
    final (icon, label, background, foreground) = switch (kind) {
      DsFeedbackKind.info => (
        Icons.info_outline,
        'Information',
        c.secondaryContainer,
        c.onSecondaryContainer,
      ),
      DsFeedbackKind.success => (
        Icons.check_circle_outline,
        'Success',
        status.successContainer,
        status.onSuccessContainer,
      ),
      DsFeedbackKind.warning => (
        Icons.warning_amber,
        'Warning',
        status.warningContainer,
        status.onWarningContainer,
      ),
      DsFeedbackKind.error => (
        Icons.error_outline,
        'Error',
        c.errorContainer,
        c.onErrorContainer,
      ),
    };
    return MergeSemantics(
      child: Semantics(
        liveRegion: true,
        child: Container(
          padding: EdgeInsets.all(t.spaceM),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(t.radius),
          ),
          child: Row(
            children: [
              Icon(icon, color: foreground, semanticLabel: kindLabel ?? label),
              SizedBox(width: t.spaceS),
              Expanded(
                child: Text(message, style: TextStyle(color: foreground)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<bool?> showDsConfirmation(
  BuildContext context, {
  required String title,
  required String message,
  String cancel = 'Cancel',
  String confirm = 'Confirm',
}) => showDialog<bool>(
  context: context,
  builder: (context) => AlertDialog(
    scrollable: true,
    title: Text(title),
    content: Text(message),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context, false),
        child: Text(cancel),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(context, true),
        child: Text(confirm),
      ),
    ],
  ),
);

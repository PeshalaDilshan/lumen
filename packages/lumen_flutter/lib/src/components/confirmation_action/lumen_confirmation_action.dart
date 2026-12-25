import 'package:flutter/widgets.dart';

import '../alert_dialog/lumen_alert_dialog.dart';
import '../button/lumen_button.dart';

/// A button that asks for explicit confirmation before invoking its callback.
class LumenConfirmationAction extends StatelessWidget {
  const LumenConfirmationAction({
    required this.child,
    required this.title,
    required this.onConfirm,
    this.description,
    this.confirmLabel = 'Confirm',
    this.cancelLabel = 'Cancel',
    this.variant = LumenButtonVariant.destructive,
    this.enabled = true,
    super.key,
  });

  final Widget child;
  final Widget title;
  final Widget? description;
  final VoidCallback onConfirm;
  final String confirmLabel;
  final String cancelLabel;
  final LumenButtonVariant variant;
  final bool enabled;

  Future<void> _show(BuildContext context) async {
    final confirmed = await LumenAlertDialog.show<bool>(
      context: context,
      builder: (dialogContext) => LumenAlertDialog(
        title: title,
        description: description,
        actions: [
          LumenAlertDialogCancel(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(cancelLabel),
          ),
          LumenAlertDialogAction(
            variant: variant,
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
    if (confirmed == true) onConfirm();
  }

  @override
  Widget build(BuildContext context) {
    return LumenButton(
      onPressed: enabled ? () => _show(context) : null,
      variant: variant,
      child: child,
    );
  }
}

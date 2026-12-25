import 'package:flutter/widgets.dart';

import '../command/lumen_command.dart';
import '../dialog/lumen_dialog.dart';

/// A modal presentation helper for an existing [LumenCommand] surface.
class LumenCommandDialog extends StatelessWidget {
  const LumenCommandDialog({required this.command, super.key});

  final LumenCommand command;

  static Future<T?> show<T>({
    required BuildContext context,
    required LumenCommand command,
    bool barrierDismissible = true,
  }) {
    return LumenDialog.show<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      barrierLabel: 'Dismiss command menu',
      builder: (_) => LumenCommandDialog(command: command),
    );
  }

  @override
  Widget build(BuildContext context) => command;
}

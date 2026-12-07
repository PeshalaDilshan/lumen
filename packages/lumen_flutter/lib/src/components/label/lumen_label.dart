import 'package:flutter/widgets.dart';

import '../../foundation/lumen_theme.dart';

/// A small, theme-aware label for form fields and grouped content.
class LumenLabel extends StatelessWidget {
  const LumenLabel({
    required this.child,
    this.isRequired = false,
    this.isDisabled = false,
    super.key,
  });

  final Widget child;
  final bool isRequired;
  final bool isDisabled;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    final color = isDisabled
        ? theme.colors.mutedForeground
        : theme.colors.foreground;
    return DefaultTextStyle(
      style: theme.typography.label.copyWith(
        color: color,
        fontWeight: FontWeight.w600,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          child,
          if (isRequired) ...[
            SizedBox(width: theme.spacing.xxs),
            Text(
              '*',
              style: theme.typography.label.copyWith(
                color: theme.colors.destructive,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

import 'package:flutter/widgets.dart';

import '../../foundation/lumen_theme.dart';

enum LumenBadgeVariant { primary, secondary, outline, destructive }

/// Compact status or category indicator.
class LumenBadge extends StatelessWidget {
  const LumenBadge({
    required this.child,
    this.variant = LumenBadgeVariant.secondary,
    super.key,
  });

  final Widget child;
  final LumenBadgeVariant variant;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    final colors = theme.colors;
    final (background, foreground, border) = switch (variant) {
      LumenBadgeVariant.primary => (
          colors.primary,
          colors.primaryForeground,
          colors.primary,
        ),
      LumenBadgeVariant.secondary => (
          colors.secondary,
          colors.secondaryForeground,
          colors.secondary,
        ),
      LumenBadgeVariant.outline => (
          const Color(0x00000000),
          colors.foreground,
          colors.border,
        ),
      LumenBadgeVariant.destructive => (
          colors.destructive,
          colors.destructiveForeground,
          colors.destructive,
        ),
    };
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: theme.spacing.sm,
        vertical: theme.spacing.xxs,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(theme.radius.full),
        border: Border.all(color: border),
      ),
      child: DefaultTextStyle(
        style: theme.typography.label.copyWith(
          color: foreground,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
        child: child,
      ),
    );
  }
}

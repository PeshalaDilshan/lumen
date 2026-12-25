import 'package:flutter/widgets.dart';

import '../../foundation/lumen_theme.dart';

/// Visual treatment for [LumenAlert].
enum LumenAlertVariant {
  /// Uses the standard surface and border colors.
  standard,

  /// Uses the destructive semantic color for important warnings and errors.
  destructive,
}

/// A composable callout for contextual information and important feedback.
class LumenAlert extends StatelessWidget {
  const LumenAlert({
    this.title,
    this.description,
    this.leading,
    this.child,
    this.variant = LumenAlertVariant.standard,
    this.semanticLabel,
    this.liveRegion = false,
    super.key,
  });

  final Widget? title;
  final Widget? description;
  final Widget? leading;
  final Widget? child;
  final LumenAlertVariant variant;
  final String? semanticLabel;
  final bool liveRegion;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    final colors = theme.colors;
    final isDestructive = variant == LumenAlertVariant.destructive;
    final foreground = isDestructive ? colors.destructive : colors.foreground;
    final border = isDestructive ? colors.destructive : colors.border;

    return Semantics(
      container: true,
      liveRegion: liveRegion,
      label: semanticLabel,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(theme.spacing.lg),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(theme.radius.md),
          border: Border.all(color: border),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (leading != null) ...[
              IconTheme(
                data: IconThemeData(color: foreground, size: 18),
                child: leading!,
              ),
              SizedBox(width: theme.spacing.md),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (title != null)
                    DefaultTextStyle(
                      style: theme.typography.label.copyWith(
                        color: foreground,
                        fontWeight: FontWeight.w600,
                      ),
                      child: title!,
                    ),
                  if (description != null) ...[
                    if (title != null) SizedBox(height: theme.spacing.xxs),
                    DefaultTextStyle(
                      style: theme.typography.body.copyWith(
                        color: isDestructive
                            ? colors.destructive
                            : colors.mutedForeground,
                      ),
                      child: description!,
                    ),
                  ],
                  if (child != null) ...[
                    if (title != null || description != null)
                      SizedBox(height: theme.spacing.md),
                    child!,
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

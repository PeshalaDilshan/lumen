import 'package:flutter/widgets.dart';

import '../../foundation/lumen_theme.dart';

/// Semantic tone for an inline callout.
enum LumenCalloutVariant {
  neutral,
  informational,
  success,
  warning,
  destructive
}

/// A composable inline message with semantic tone and optional actions.
class LumenCallout extends StatelessWidget {
  const LumenCallout({
    required this.title,
    this.description,
    this.icon,
    this.action,
    this.variant = LumenCalloutVariant.neutral,
    this.semanticLabel,
    super.key,
  });

  final Widget title;
  final Widget? description;
  final Widget? icon;
  final Widget? action;
  final LumenCalloutVariant variant;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    final color = switch (variant) {
      LumenCalloutVariant.neutral => theme.colors.muted,
      LumenCalloutVariant.informational => theme.colors.accent,
      LumenCalloutVariant.success => theme.colors.secondary,
      LumenCalloutVariant.warning => theme.colors.focus,
      LumenCalloutVariant.destructive => theme.colors.destructive,
    };
    final foreground = variant == LumenCalloutVariant.destructive
        ? theme.colors.destructiveForeground
        : theme.colors.foreground;

    return Semantics(
      container: true,
      liveRegion: variant == LumenCalloutVariant.destructive,
      label: semanticLabel,
      child: Container(
        padding: EdgeInsets.all(theme.spacing.md),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(theme.radius.md),
          border: Border.all(color: theme.colors.border),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (icon != null) ...[
              IconTheme(
                data: IconThemeData(color: foreground, size: 20),
                child: icon!,
              ),
              SizedBox(width: theme.spacing.sm),
            ],
            Expanded(
              child: DefaultTextStyle(
                style: theme.typography.body.copyWith(color: foreground),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DefaultTextStyle(
                      style: theme.typography.label.copyWith(
                        color: foreground,
                        fontWeight: FontWeight.w600,
                      ),
                      child: title,
                    ),
                    if (description != null) ...[
                      SizedBox(height: theme.spacing.xxs),
                      description!,
                    ],
                    if (action != null) ...[
                      SizedBox(height: theme.spacing.sm),
                      action!,
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

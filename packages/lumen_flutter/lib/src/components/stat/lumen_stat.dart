import 'package:flutter/widgets.dart';

import '../../foundation/lumen_theme.dart';
import '../card/lumen_card.dart';

/// Groups metric cards into a constraint-friendly, wrapping layout.
class LumenStatGroup extends StatelessWidget {
  const LumenStatGroup({
    required this.children,
    this.spacing,
    this.runSpacing,
    super.key,
  })  : assert(spacing == null || spacing >= 0),
        assert(runSpacing == null || runSpacing >= 0);

  final List<Widget> children;
  final double? spacing;
  final double? runSpacing;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    return Wrap(
      spacing: spacing ?? theme.spacing.md,
      runSpacing: runSpacing ?? theme.spacing.md,
      children: children,
    );
  }
}

/// Presents a labeled metric with optional supporting content and trend.
class LumenStat extends StatelessWidget {
  const LumenStat({
    required this.label,
    required this.value,
    this.description,
    this.change,
    this.width = 240,
    super.key,
  }) : assert(width > 0);

  final Widget label;
  final Widget value;
  final Widget? description;
  final LumenStatChange? change;
  final double width;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    return SizedBox(
      width: width,
      child: LumenCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            DefaultTextStyle(
              style: theme.typography.label.copyWith(
                color: theme.colors.mutedForeground,
              ),
              child: label,
            ),
            SizedBox(height: theme.spacing.sm),
            DefaultTextStyle(
              style: theme.typography.title.copyWith(
                color: theme.colors.foreground,
                fontWeight: FontWeight.w600,
              ),
              child: value,
            ),
            if (description != null || change != null) ...[
              SizedBox(height: theme.spacing.sm),
              Wrap(
                spacing: theme.spacing.sm,
                runSpacing: theme.spacing.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (change != null) change!,
                  if (description != null)
                    DefaultTextStyle(
                      style: theme.typography.caption.copyWith(
                        color: theme.colors.mutedForeground,
                      ),
                      child: description!,
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Shows a textual metric trend with a direction that is not conveyed by color
/// alone.
class LumenStatChange extends StatelessWidget {
  const LumenStatChange({
    required this.child,
    required this.semanticLabel,
    required this.direction,
    super.key,
  });

  final Widget child;
  final String semanticLabel;
  final LumenStatChangeDirection direction;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    final (indicator, color) = switch (direction) {
      LumenStatChangeDirection.increase => ('↑', theme.colors.primary),
      LumenStatChangeDirection.decrease => ('↓', theme.colors.destructive),
      LumenStatChangeDirection.neutral => ('–', theme.colors.mutedForeground),
    };
    return Semantics(
      label: semanticLabel,
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              indicator,
              style: theme.typography.label.copyWith(color: color),
            ),
            SizedBox(width: theme.spacing.xxs),
            DefaultTextStyle(
              style: theme.typography.label.copyWith(
                color: theme.colors.foreground,
                fontWeight: FontWeight.w600,
              ),
              child: child,
            ),
          ],
        ),
      ),
    );
  }
}

enum LumenStatChangeDirection { increase, decrease, neutral }

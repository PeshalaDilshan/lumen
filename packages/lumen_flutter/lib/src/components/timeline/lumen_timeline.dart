import 'package:flutter/widgets.dart';

import '../../foundation/lumen_theme.dart';

/// Lays out chronological events along a shared vertical axis.
class LumenTimeline extends StatelessWidget {
  const LumenTimeline({
    required this.children,
    this.spacing = 0,
    super.key,
  }) : assert(spacing >= 0);

  final List<Widget> children;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var index = 0; index < children.length; index++) ...[
          if (index > 0 && spacing > 0) SizedBox(height: spacing),
          children[index],
        ],
      ],
    );
  }
}

/// A single event in a [LumenTimeline].
class LumenTimelineItem extends StatelessWidget {
  const LumenTimelineItem({
    required this.title,
    this.description,
    this.timestamp,
    this.indicator,
    this.isLast = false,
    super.key,
  });

  final Widget title;
  final Widget? description;
  final Widget? timestamp;
  final Widget? indicator;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 16,
            child: Column(
              children: [
                indicator ??
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: theme.colors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: const SizedBox.square(dimension: 10),
                    ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 1,
                      margin: EdgeInsets.symmetric(
                        vertical: theme.spacing.xxs,
                      ),
                      color: theme.colors.border,
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(width: theme.spacing.md),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: theme.spacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Wrap(
                    spacing: theme.spacing.sm,
                    runSpacing: theme.spacing.xxs,
                    crossAxisAlignment: WrapCrossAlignment.start,
                    children: [
                      DefaultTextStyle(
                        style: theme.typography.label.copyWith(
                          color: theme.colors.foreground,
                          fontWeight: FontWeight.w600,
                        ),
                        child: title,
                      ),
                      if (timestamp != null)
                        DefaultTextStyle(
                          style: theme.typography.caption.copyWith(
                            color: theme.colors.mutedForeground,
                          ),
                          child: timestamp!,
                        ),
                    ],
                  ),
                  if (description != null) ...[
                    SizedBox(height: theme.spacing.xxs),
                    DefaultTextStyle(
                      style: theme.typography.body.copyWith(
                        color: theme.colors.mutedForeground,
                      ),
                      child: description!,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

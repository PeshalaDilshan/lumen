import 'package:flutter/widgets.dart';

import '../../foundation/lumen_theme.dart';

/// Semantic status categories rendered by [LumenStatusIndicator].
enum LumenStatusIndicatorVariant { neutral, positive, warning, negative, info }

/// A compact status marker with a text label and non-color state cue.
class LumenStatusIndicator extends StatelessWidget {
  const LumenStatusIndicator({
    required this.label,
    this.variant = LumenStatusIndicatorVariant.neutral,
    this.showDot = true,
    this.semanticLabel,
    super.key,
  });

  final String label;
  final LumenStatusIndicatorVariant variant;
  final bool showDot;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    final color = switch (variant) {
      LumenStatusIndicatorVariant.neutral => theme.colors.mutedForeground,
      LumenStatusIndicatorVariant.positive => theme.colors.primary,
      LumenStatusIndicatorVariant.warning => theme.colors.accentForeground,
      LumenStatusIndicatorVariant.negative => theme.colors.destructive,
      LumenStatusIndicatorVariant.info => theme.colors.focus,
    };
    return Semantics(
      label: semanticLabel ?? label,
      container: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDot) ...[
            ExcludeSemantics(
              child: DecoratedBox(
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                child: const SizedBox.square(dimension: 8),
              ),
            ),
            SizedBox(width: theme.spacing.xs),
          ],
          ExcludeSemantics(
            child: DefaultTextStyle(
              style: theme.typography.label.copyWith(color: color),
              child: Text(label),
            ),
          ),
        ],
      ),
    );
  }
}

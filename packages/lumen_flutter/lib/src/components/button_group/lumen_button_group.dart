import 'package:flutter/widgets.dart';

import '../../foundation/lumen_theme.dart';

/// Layout direction for [LumenButtonGroup].
enum LumenButtonGroupOrientation {
  /// Places actions in a horizontal row.
  horizontal,

  /// Places actions in a vertical column.
  vertical,
}

/// Composes related actions into a semantic group.
///
/// Buttons retain their own variants, focus behavior, and activation logic.
/// The group only controls layout and shared spacing.
class LumenButtonGroup extends StatelessWidget {
  const LumenButtonGroup({
    required this.children,
    this.orientation = LumenButtonGroupOrientation.horizontal,
    this.spacing,
    this.runSpacing,
    this.semanticLabel,
    super.key,
  });

  /// Actions and optional separators displayed by the group.
  final List<Widget> children;

  /// Layout direction for the actions.
  final LumenButtonGroupOrientation orientation;

  /// Gap between adjacent actions. Defaults to the theme's extra-small gap.
  final double? spacing;

  /// Gap between wrapped rows in horizontal orientation.
  final double? runSpacing;

  /// Optional accessible name for the group.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    final gap = spacing ?? theme.spacing.xs;

    final content = orientation == LumenButtonGroupOrientation.horizontal
        ? Wrap(
            spacing: gap,
            runSpacing: runSpacing ?? gap,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: children,
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var index = 0; index < children.length; index++) ...[
                if (index > 0) SizedBox(height: gap),
                children[index],
              ],
            ],
          );

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: content,
    );
  }
}

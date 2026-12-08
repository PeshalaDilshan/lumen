import 'package:flutter/widgets.dart';

/// Layout direction for [LumenToggleGroup].
enum LumenToggleGroupOrientation { horizontal, vertical }

/// Arranges related toggle controls without owning their selection state.
///
/// Each child remains responsible for its own semantics, focus, and activation.
class LumenToggleGroup extends StatelessWidget {
  const LumenToggleGroup({
    required this.children,
    this.orientation = LumenToggleGroupOrientation.horizontal,
    this.spacing = 4,
    this.runSpacing = 4,
    this.semanticLabel,
    super.key,
  });

  final List<Widget> children;
  final LumenToggleGroupOrientation orientation;
  final double spacing;
  final double runSpacing;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final content = orientation == LumenToggleGroupOrientation.horizontal
        ? Wrap(
            spacing: spacing,
            runSpacing: runSpacing,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: children,
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var index = 0; index < children.length; index++) ...[
                if (index > 0) SizedBox(height: spacing),
                children[index],
              ],
            ],
          );

    if (semanticLabel == null) return content;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: content,
    );
  }
}

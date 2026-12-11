import 'package:flutter/widgets.dart';

/// Places independent floating controls in a responsive group.
///
/// The children retain ownership of their own glass surfaces and interactions.
/// Use [LumenGlassIconButton] for circular actions.
class LumenGlassFloatingControls extends StatelessWidget {
  const LumenGlassFloatingControls({
    required this.children,
    this.semanticLabel = 'Floating controls',
    this.direction = Axis.horizontal,
    this.spacing = 12,
    this.runSpacing = 12,
    this.alignment = WrapAlignment.start,
    super.key,
  })  : assert(spacing >= 0),
        assert(runSpacing >= 0);

  final List<Widget> children;
  final String semanticLabel;
  final Axis direction;
  final double spacing;
  final double runSpacing;
  final WrapAlignment alignment;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: Wrap(
        direction: direction,
        spacing: spacing,
        runSpacing: runSpacing,
        alignment: alignment,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: children,
      ),
    );
  }
}

import 'package:flutter/widgets.dart';

/// A constraint-aware grid that derives its column count from available width.
class LumenGrid extends StatelessWidget {
  const LumenGrid({
    required this.children,
    this.minItemWidth = 240,
    this.mainAxisSpacing = 16,
    this.crossAxisSpacing = 16,
    this.padding,
    this.shrinkWrap = false,
    this.physics,
    super.key,
  })  : assert(minItemWidth > 0),
        assert(mainAxisSpacing >= 0),
        assert(crossAxisSpacing >= 0);

  final List<Widget> children;
  final double minItemWidth;
  final double mainAxisSpacing;
  final double crossAxisSpacing;
  final EdgeInsetsGeometry? padding;
  final bool shrinkWrap;
  final ScrollPhysics? physics;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width =
            constraints.hasBoundedWidth ? constraints.maxWidth : minItemWidth;
        final columns =
            (width / (minItemWidth + crossAxisSpacing)).floor().clamp(1, 100);
        return GridView.count(
          crossAxisCount: columns,
          mainAxisSpacing: mainAxisSpacing,
          crossAxisSpacing: crossAxisSpacing,
          padding: padding,
          shrinkWrap: shrinkWrap,
          physics: physics,
          children: children,
        );
      },
    );
  }
}

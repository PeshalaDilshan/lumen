import 'package:flutter/widgets.dart';

import '../../foundation/lumen_theme.dart';

/// A bordered panel for composing resizable or multi-column layouts.
class LumenPanel extends StatelessWidget {
  const LumenPanel({
    required this.child,
    this.title,
    this.flex = 1,
    this.minExtent = 0,
    this.maxExtent,
    super.key,
  })  : assert(flex > 0),
        assert(minExtent >= 0),
        assert(maxExtent == null || maxExtent >= minExtent);

  final Widget child;
  final Widget? title;
  final int flex;
  final double minExtent;
  final double? maxExtent;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    return Container(
      constraints: BoxConstraints(
        minWidth: minExtent,
        maxWidth: maxExtent ?? double.infinity,
      ),
      decoration: BoxDecoration(border: Border.all(color: theme.colors.border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null)
            Padding(
              padding: EdgeInsets.all(theme.spacing.md),
              child: DefaultTextStyle(
                style: theme.typography.label
                    .copyWith(color: theme.colors.foreground),
                child: title!,
              ),
            ),
          Expanded(child: child),
        ],
      ),
    );
  }
}

/// Lays out panels along one axis with explicit flex ownership.
class LumenPanelGroup extends StatelessWidget {
  const LumenPanelGroup({
    required this.children,
    this.axis = Axis.horizontal,
    this.spacing = 0,
    super.key,
  });

  final List<LumenPanel> children;
  final Axis axis;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    final arranged = <Widget>[];
    for (var index = 0; index < children.length; index++) {
      if (index > 0 && spacing > 0) {
        arranged.add(
          SizedBox(
            width: axis == Axis.horizontal ? spacing : null,
            height: axis == Axis.vertical ? spacing : null,
          ),
        );
      }
      arranged
          .add(Expanded(flex: children[index].flex, child: children[index]));
    }
    return Flex(
      direction: axis,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: arranged.isEmpty
          ? [Center(child: Text('No panels', style: theme.typography.body))]
          : arranged,
    );
  }
}

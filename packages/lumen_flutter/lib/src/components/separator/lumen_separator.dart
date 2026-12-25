import 'package:flutter/widgets.dart';

import '../../foundation/lumen_theme.dart';

enum LumenSeparatorOrientation { horizontal, vertical }

/// A subtle divider between related pieces of content.
class LumenSeparator extends StatelessWidget {
  const LumenSeparator({
    this.orientation = LumenSeparatorOrientation.horizontal,
    this.thickness = 1,
    this.indent = 0,
    super.key,
  });

  final LumenSeparatorOrientation orientation;
  final double thickness;
  final double indent;

  @override
  Widget build(BuildContext context) {
    final color = LumenTheme.of(context).colors.border;
    return Semantics(
      container: true,
      child: SizedBox(
        width: orientation == LumenSeparatorOrientation.horizontal
            ? double.infinity
            : thickness,
        height: orientation == LumenSeparatorOrientation.horizontal
            ? thickness
            : double.infinity,
        child: Padding(
          padding: orientation == LumenSeparatorOrientation.horizontal
              ? EdgeInsetsDirectional.only(start: indent)
              : EdgeInsetsDirectional.only(top: indent),
          child: ColoredBox(color: color),
        ),
      ),
    );
  }
}

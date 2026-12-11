import 'package:flutter/widgets.dart';
import 'package:lumen_flutter/lumen_flutter.dart';

import '../layers/lumen_glass_layer.dart';
import '../materials/lumen_glass_appearance.dart';
import '../materials/lumen_glass_material.dart';

/// A pill-shaped glass surface for a related set of toolbar actions.
///
/// Pass existing Lumen buttons or custom controls as [children]. The toolbar
/// owns only the shared surface and layout, not action state or behavior.
class LumenGlassToolbar extends StatelessWidget {
  const LumenGlassToolbar({
    required this.children,
    this.semanticLabel = 'Toolbar',
    this.variant = LumenGlassVariant.regular,
    this.padding = const EdgeInsets.all(6),
    this.spacing = 4,
    this.mainAxisAlignment = MainAxisAlignment.center,
    super.key,
  }) : assert(spacing >= 0);

  final List<Widget> children;
  final String semanticLabel;
  final LumenGlassVariant variant;
  final EdgeInsetsGeometry padding;
  final double spacing;
  final MainAxisAlignment mainAxisAlignment;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    final radius = BorderRadius.circular(999);
    final material = LumenGlassMaterial(
      variant: variant,
      tint: theme.colors.surface,
      tintOpacity: theme.isDark ? 0.16 : 0.20,
      borderColor: theme.colors.border,
      borderOpacity: 0.32,
      borderRadius: radius,
    ).toDefinition();

    final actions = <Widget>[];
    for (var index = 0; index < children.length; index++) {
      if (index > 0) actions.add(SizedBox(width: spacing));
      actions.add(children[index]);
    }

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: LumenGlassBlendGroup(
        blend: 16,
        child: LumenSurface(
          material: material,
          child: Padding(
            padding: padding,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: mainAxisAlignment,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: actions,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

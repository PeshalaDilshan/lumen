import 'package:flutter/widgets.dart';

import '../foundation/lumen_theme.dart';
import '../materials/lumen_material_definition.dart';
import 'rendering_context.dart';

/// Renders a material using the active theme renderer or core decoration.
///
/// This is the shared integration point for Lumen components. Components
/// remain in lumen_flutter; optional packages only provide rendering engines.
class LumenSurface extends StatelessWidget {
  const LumenSurface({
    required this.material,
    required this.child,
    super.key,
  });

  final LumenMaterialDefinition material;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.maybeOf(context);
    final renderer = theme?.surfaceRenderer;

    // Avoid collecting MediaQuery, View and Directionality data when the
    // application has not installed an optional renderer.
    if (theme != null && renderer != null) {
      final renderingContext = LumenRenderingContext.fromContext(
        context,
        brightness: theme.isDark ? Brightness.dark : Brightness.light,
        reduceMotion: theme.reduceMotion,
      );
      if (renderer.canRender(material, renderingContext)) {
        return renderer.buildSurface(
          context: context,
          material: material,
          renderingContext: renderingContext,
          child: child,
        );
      }
    }

    Widget content = child;
    if (material.clipContent && material.borderRadius != null) {
      content = ClipRRect(
        borderRadius: material.borderRadius!,
        child: content,
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: material.color == null
            ? null
            : material.color!.withOpacity(material.opacity),
        borderRadius: material.borderRadius,
        border: material.border,
        boxShadow: material.shadows,
      ),
      child: content,
    );
  }
}

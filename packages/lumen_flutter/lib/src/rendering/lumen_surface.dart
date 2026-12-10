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

    Widget buildFallback() {
      // A glass material must remain legible when its optional renderer is
      // absent. Use a stable, mostly opaque core surface rather than silently
      // rendering a transparent box.
      final isGlass = material.type == LumenMaterialType.glass;
      final fallbackColor = material.color ??
          (isGlass
              ? theme?.colors.surface ?? const Color(0xFFF7F8FC)
              : null);
      final fallbackOpacity = isGlass && material.opacity < 0.72
          ? 0.94
          : material.opacity;
      final fallbackBorder = material.border ??
          (isGlass
              ? Border.all(
                  color: theme?.colors.border ?? const Color(0x44909090),
                )
              : null);

      Widget content = child;
      if (material.clipContent && material.borderRadius != null) {
        content = ClipRRect(
          borderRadius: material.borderRadius!,
          child: content,
        );
      }

      return DecoratedBox(
        decoration: BoxDecoration(
          color: fallbackColor == null
              ? null
              : fallbackColor.withOpacity(fallbackOpacity),
          borderRadius: material.borderRadius,
          border: fallbackBorder,
          boxShadow: material.shadows,
        ),
        child: content,
      );
    }

    // Avoid collecting MediaQuery, View and Directionality data when the
    // application has not installed an optional renderer.
    if (renderer == null || theme == null) {
      return buildFallback();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        // Renderers receive a concrete size only when both axes are bounded.
        // Unbounded layouts remain valid and are represented by null.
        final surfaceSize = constraints.hasBoundedWidth &&
                constraints.hasBoundedHeight
            ? constraints.biggest
            : null;
        final renderingContext = LumenRenderingContext.fromContext(
          context,
          surfaceSize: surfaceSize,
          brightness: theme.isDark ? Brightness.dark : Brightness.light,
          reduceMotion: theme.reduceMotion,
        );
        if (!renderer.canRender(material, renderingContext)) {
          return buildFallback();
        }

        return renderer.buildSurface(
          context: context,
          material: material,
          renderingContext: renderingContext,
          child: child,
        );
      },
    );
  }
}

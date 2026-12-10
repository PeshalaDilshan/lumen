import 'package:flutter/widgets.dart';

import '../foundation/lumen_theme.dart';
import '../materials/lumen_material_definition.dart';
import 'rendering_capabilities.dart';
import 'rendering_context.dart';

/// Contract implemented by optional packages that render Lumen materials.
///
/// Implementations must not assume that every requested material can be
/// rendered on every platform. Components should use [canRender] and retain
/// a core fallback when the renderer declines a material.
abstract interface class LumenSurfaceRenderer {
  /// Stable identifier for diagnostics and renderer selection.
  String get id;

  /// Features supported by this renderer on its current implementation.
  LumenRenderingCapabilities get capabilities;

  /// Whether this renderer can handle [material] in the supplied [context].
  bool canRender(
    LumenMaterialDefinition material,
    LumenRenderingContext context,
  );

  /// Builds the visual surface while preserving the supplied child.
  Widget buildSurface({
    required BuildContext context,
    required LumenMaterialDefinition material,
    required LumenRenderingContext renderingContext,
    required Widget child,
  });
}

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
    final renderer = LumenTheme.maybeOf(context)?.surfaceRenderer;
    final renderingContext = LumenRenderingContext.fromContext(context);

    if (renderer != null && renderer.canRender(material, renderingContext)) {
      return renderer.buildSurface(
        context: context,
        material: material,
        renderingContext: renderingContext,
        child: child,
      );
    }

    Widget content = child;
    if (material.clipContent && material.borderRadius != null) {
      content = ClipRRect(
        borderRadius: material.borderRadius!,
        child: content,
      );
    }

    final color = material.color;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color == null ? null : color.withOpacity(material.opacity),
        borderRadius: material.borderRadius,
        border: material.border,
        boxShadow: material.shadows,
      ),
      child: content,
    );
  }
}

import 'package:flutter/painting.dart';
import 'package:flutter/widgets.dart';

import 'material_definition.dart';
import 'rendering_capabilities.dart';
import 'rendering_context.dart';

/// Contract implemented by core and extension surface renderers.
///
/// Implementations must not assume that optional rendering capabilities are
/// available unless they advertise them through [capabilities].
abstract class LumenSurfaceRenderer {
  const LumenSurfaceRenderer();

  /// Stable identifier for diagnostics and renderer selection.
  String get id;

  /// Features implemented by this renderer.
  LumenRenderingCapabilities get capabilities;

  /// Builds a surface using [material] while preserving [child] semantics.
  Widget buildSurface({
    required LumenRenderingContext context,
    required LumenMaterialDefinition material,
    required Widget child,
    BorderRadiusGeometry? borderRadius,
    Clip clipBehavior = Clip.antiAlias,
  });
}

/// Predictable renderer used when no optional renderer is configured.
///
/// Advanced requests such as backdrop blur are intentionally ignored here;
/// the component remains usable with a conventional decorated surface.
class LumenDefaultSurfaceRenderer extends LumenSurfaceRenderer {
  const LumenDefaultSurfaceRenderer();

  @override
  String get id => 'lumen.basic';

  @override
  LumenRenderingCapabilities get capabilities =>
      LumenRenderingCapabilities.basic;

  @override
  Widget buildSurface({
    required LumenRenderingContext context,
    required LumenMaterialDefinition material,
    required Widget child,
    BorderRadiusGeometry? borderRadius,
    Clip clipBehavior = Clip.antiAlias,
  }) {
    final color = (material.color ?? context.colors.surface)
        .withOpacity(material.opacity);
    final border = material.borderColor == null || material.borderWidth == 0
        ? null
        : Border.all(
            color: material.borderColor!,
            width: material.borderWidth,
          );
    final shadows = material.elevation == 0
        ? null
        : <BoxShadow>[
            BoxShadow(
              color: const Color(0x26000000),
              blurRadius: material.elevation * 2,
              offset: Offset(0, material.elevation),
            ),
          ];

    Widget surface = DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: borderRadius,
        border: border,
        boxShadow: shadows,
      ),
      child: child,
    );

    if (borderRadius != null && clipBehavior != Clip.none) {
      surface = ClipRRect(
        borderRadius: borderRadius,
        clipBehavior: clipBehavior,
        child: surface,
      );
    }

    return surface;
  }
}

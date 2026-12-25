import 'package:flutter/widgets.dart';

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

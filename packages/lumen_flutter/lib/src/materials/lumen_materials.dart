import '../rendering/material_definition.dart';

/// Reusable, rendering-neutral material definitions for Lumen components.
abstract final class LumenMaterials {
  /// Standard opaque surface.
  static const surface = LumenMaterialDefinition.solid();

  /// Slightly elevated surface for floating component containers.
  static const elevated = LumenMaterialDefinition.solid(elevation: 4);

  /// Translucent surface hint for an installed capable renderer.
  static const translucent = LumenMaterialDefinition.translucent();
}

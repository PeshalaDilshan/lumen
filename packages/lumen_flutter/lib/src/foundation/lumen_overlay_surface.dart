import 'package:flutter/widgets.dart';

import '../materials/lumen_material_definition.dart';
import '../rendering/lumen_surface.dart';
import 'lumen_theme.dart';

/// Shared visual surface for floating and modal Lumen overlays.
class LumenOverlaySurface extends StatelessWidget {
  const LumenOverlaySurface({
    required this.child,
    this.padding = EdgeInsets.zero,
    this.width,
    this.maxWidth,
    this.maxHeight,
    this.borderRadius,
    this.elevation = 2,
    this.material,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double? width;
  final double? maxWidth;
  final double? maxHeight;
  final BorderRadiusGeometry? borderRadius;
  final int elevation;

  /// Optional material used by the shared overlay surface.
  final LumenMaterialDefinition? material;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    final radius = borderRadius ?? BorderRadius.circular(theme.radius.lg);
    final resolvedRadius = radius.resolve(Directionality.of(context));
    final effectiveMaterial = material ?? theme.surfaceMaterial;
    final shadows = switch (elevation) {
      0 => const <BoxShadow>[],
      1 => theme.shadows.level1,
      2 => theme.shadows.level2,
      _ => theme.shadows.level3,
    };

    final content = Container(
      width: width,
      padding: padding,
      constraints: BoxConstraints(
        maxWidth: maxWidth ?? double.infinity,
        maxHeight: maxHeight ?? double.infinity,
      ),
      clipBehavior: Clip.none,
      child: child,
    );

    if (effectiveMaterial == null) {
      return Container(
        width: width,
        padding: padding,
        constraints: BoxConstraints(
          maxWidth: maxWidth ?? double.infinity,
          maxHeight: maxHeight ?? double.infinity,
        ),
        decoration: BoxDecoration(
          color: theme.colors.surface,
          border: Border.all(color: theme.colors.border),
          borderRadius: radius,
          boxShadow: shadows,
        ),
        clipBehavior: Clip.antiAlias,
        child: child,
      );
    }

    return LumenSurface(
      material: effectiveMaterial.copyWith(
        color: effectiveMaterial.color ?? theme.colors.surface,
        borderRadius: effectiveMaterial.borderRadius ?? resolvedRadius,
        border: effectiveMaterial.border ??
            Border.all(color: theme.colors.border),
        shadows: effectiveMaterial.shadows.isEmpty ? shadows : effectiveMaterial.shadows,
      ),
      child: content,
    );
  }
}

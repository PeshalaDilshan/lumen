import 'dart:ui' show ImageFilter;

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
    final elevationShadows = switch (material.elevation) {
      <= 0 => const <BoxShadow>[],
      <= 1 => theme?.shadows.level1 ?? const <BoxShadow>[],
      <= 2 => theme?.shadows.level2 ?? const <BoxShadow>[],
      _ => theme?.shadows.level3 ?? const <BoxShadow>[],
    };
    final resolvedMaterial = material.shadows.isEmpty &&
            elevationShadows.isNotEmpty
        ? material.copyWith(shadows: elevationShadows)
        : material;

    Widget buildFallback() {
      // A glass material must remain legible when its optional renderer is
      // absent. Use a stable, mostly opaque core surface rather than silently
      // rendering a transparent box.
      final isGlass = resolvedMaterial.type == LumenMaterialType.glass;
      final hasTintedFallback =
          isGlass || resolvedMaterial.type == LumenMaterialType.translucent;
      final fallbackColor = resolvedMaterial.color ??
          (hasTintedFallback
              ? theme?.colors.surface ?? const Color(0xFFF7F8FC)
              : null);
      final fallbackOpacity = isGlass && resolvedMaterial.opacity < 0.72
          ? 0.94
          : resolvedMaterial.opacity;
      final fallbackBorder = resolvedMaterial.border ??
          (isGlass
              ? Border.all(
                  color: theme?.colors.border ?? const Color(0x44909090),
                )
              : null);

      Widget content = child;
      final blurSigma = resolvedMaterial.blurSigma;
      if (!isGlass && blurSigma != null && blurSigma > 0) {
        content = BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: blurSigma,
            sigmaY: blurSigma,
          ),
          child: content,
        );
      }
      if (resolvedMaterial.clipContent &&
          resolvedMaterial.borderRadius != null) {
        content = ClipRRect(
          borderRadius: resolvedMaterial.borderRadius!,
          child: content,
        );
      }

      return DecoratedBox(
        decoration: BoxDecoration(
          color: fallbackColor == null
              ? null
              : fallbackColor.withOpacity(fallbackOpacity),
          borderRadius: resolvedMaterial.borderRadius,
          border: fallbackBorder,
          boxShadow: resolvedMaterial.shadows,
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
        if (!renderer.canRender(resolvedMaterial, renderingContext)) {
          return buildFallback();
        }

        return renderer.buildSurface(
          context: context,
          material: resolvedMaterial,
          renderingContext: renderingContext,
          child: child,
        );
      },
    );
  }
}

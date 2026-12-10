import 'package:flutter/widgets.dart';
import 'package:liquid_glass_renderer/liquid_glass_renderer.dart' as liquid;
import 'package:lumen_flutter/lumen_flutter.dart';

import 'compositing/lumen_glass_compositing.dart';
import 'lighting/lumen_glass_lighting.dart';
import 'refraction/lumen_glass_refraction.dart';

/// Liquid Glass surface renderer backed by the dedicated GPU renderer.
class LumenGlassRenderer implements LumenSurfaceRenderer {
  const LumenGlassRenderer({
    this.lighting = const LumenGlassLighting(),
    this.refraction = const LumenGlassRefraction(),
    this.compositing = const LumenGlassCompositing(),
  });

  final LumenGlassLighting lighting;
  final LumenGlassRefraction refraction;
  final LumenGlassCompositing compositing;

  @override
  String get id => 'lumen_glass';

  @override
  LumenRenderingCapabilities get capabilities {
    final features = <LumenRenderingFeature>{
      LumenRenderingFeature.backdropBlur,
      LumenRenderingFeature.lighting,
      LumenRenderingFeature.shaders,
    };
    if (refraction.isEnabled) features.add(LumenRenderingFeature.refraction);
    // The upstream geometry renderer currently owns its blend pipeline and
    // does not expose arbitrary BackdropFilter blend-mode overrides.
    return LumenRenderingCapabilities(features: features);
  }

  @override
  bool canRender(LumenMaterialDefinition material, LumenRenderingContext context) =>
      material.type == LumenMaterialType.glass;

  @override
  Widget buildSurface({
    required BuildContext context,
    required LumenMaterialDefinition material,
    required LumenRenderingContext renderingContext,
    required Widget child,
  }) {
    final radius = material.borderRadius ?? BorderRadius.zero;
    final blur = material.blurSigma ?? 18;
    final tint = material.color ??
        (renderingContext.isDark
            ? const Color(0xFF20232B)
            : const Color(0xFFF7F8FC));
    final shadows =
        material.shadows.isEmpty ? lighting.createShadows() : material.shadows;

    Widget content = child;
    if (material.border != null || lighting.highlightOpacity > 0) {
      content = DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          border: material.border ?? lighting.createHighlightBorder(),
        ),
        child: content,
      );
    }

    return liquid.LiquidGlass.auto(
      shape: liquid.LiquidRoundedRectangle(borderRadius: radius.topLeft.x),
      settings: liquid.LiquidGlassSettings(
        frost: blur,
        refractionHeight: 20,
        refractionAmount: refraction.isEnabled
            ? 60 * (refraction.strength / 0.018)
            : 0,
        dispersion: refraction.chromaticAberration * 1000,
        highlight: lighting.highlightOpacity,
        contourStrength: lighting.highlightOpacity,
        contourDirectionality: 0.77,
        bevelShadowStrength: lighting.shadowOpacity,
      ),
      appearance: liquid.LiquidGlassAppearance(
        tint: tint.withOpacity(material.opacity),
      ),
      shadows: shadows,
      clipBehavior: material.clipContent ? Clip.hardEdge : Clip.none,
      child: content,
    );
  }
}

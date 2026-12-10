import 'package:flutter/widgets.dart';
import 'package:lumen_flutter/lumen_flutter.dart';

import 'compositing/lumen_glass_compositing.dart';
import 'engine/lumen_glass_engine_adapter.dart';
import 'lighting/lumen_glass_lighting.dart';
import 'materials/lumen_glass_appearance.dart';
import 'materials/lumen_glass_settings.dart';
import 'refraction/lumen_glass_refraction.dart';

/// Lumen surface renderer backed by the optional Lumen Glass engine.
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
    if (refraction.isEnabled) {
      features.add(LumenRenderingFeature.refraction);
    }
    return LumenRenderingCapabilities(features: features);
  }

  @override
  bool canRender(
    LumenMaterialDefinition material,
    LumenRenderingContext context,
  ) => material.type == LumenMaterialType.glass;

  @override
  Widget buildSurface({
    required BuildContext context,
    required LumenMaterialDefinition material,
    required LumenRenderingContext renderingContext,
    required Widget child,
  }) {
    final radius = material.borderRadius ?? BorderRadius.zero;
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

    return LumenGlassEngineAdapter.buildSurface(
      borderRadius: radius,
      settings: LumenGlassSettings(
        blurSigma: material.blurSigma ?? 18,
        refractionHeight: 20 + (refraction.opticalDepth * 20),
        refractionAmount: refraction.isEnabled
            ? 60 * (refraction.strength / 0.018)
            : 0,
        dispersion: refraction.chromaticAberration * 1000,
        highlight: lighting.highlightOpacity,
        contourStrength: lighting.highlightOpacity,
        contourDirectionality: 0.77,
        bevelShadowStrength: lighting.shadowOpacity,
      ),
      appearance: LumenGlassAppearance(
        tint: tint.withOpacity(material.opacity),
      ),
      shadows: shadows,
      clipContent: material.clipContent,
      child: content,
    );
  }
}

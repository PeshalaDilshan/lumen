import 'package:flutter/widgets.dart';
import 'package:lumen_flutter/lumen_flutter.dart';

import 'engine/lumen_glass_engine_adapter.dart';
import 'layers/lumen_glass_render_scope.dart';
import 'materials/lumen_glass_accessibility.dart';
import 'materials/lumen_glass_appearance.dart';
import 'materials/lumen_glass_material.dart';
import 'materials/lumen_glass_settings.dart';

/// Lumen surface renderer backed by the optional Lumen Glass engine.
class LumenGlassRenderer implements LumenSurfaceRenderer {
  const LumenGlassRenderer({
    this.settings = const LumenGlassSettings(),
    this.accessibility = const LumenGlassAccessibility(),
  });

  /// Base optical profile used when a surface is not inside a shared layer.
  final LumenGlassSettings settings;

  /// Accessibility adaptations applied to standalone glass surfaces.
  final LumenGlassAccessibility accessibility;

  @override
  String get id => 'lumen_glass';

  @override
  LumenRenderingCapabilities get capabilities {
    final features = <LumenRenderingFeature>{
      LumenRenderingFeature.backdropBlur,
      LumenRenderingFeature.lighting,
    };

    // Full geometric refraction is only reported after the Flutter GPU
    // geometry bundle has actually initialized on a supported backend.
    if (settings.refractionAmount != 0 &&
        LumenGlassEngineAdapter.supportsNativeRefraction) {
      features
        ..add(LumenRenderingFeature.shaders)
        ..add(LumenRenderingFeature.refraction);
    }

    return LumenRenderingCapabilities(features: features);
  }

  @override
  bool canRender(
    LumenMaterialDefinition material,
    LumenRenderingContext context,
  ) {
    final extensionData = material.extensionData;
    if (material.type != LumenMaterialType.glass ||
        (extensionData != null &&
            (extensionData.extensionId != id ||
                extensionData is! LumenGlassMaterialData))) {
      return false;
    }

    // The current geometry engine only models a uniform circular
    // superellipse. Decline unsupported shapes so LumenSurface uses its
    // opaque fallback instead of reaching the adapter's debug assertion.
    final radius = material.borderRadius ?? BorderRadius.zero;
    final values = [
      radius.topLeft.x,
      radius.topLeft.y,
      radius.topRight.x,
      radius.topRight.y,
      radius.bottomLeft.x,
      radius.bottomLeft.y,
      radius.bottomRight.x,
      radius.bottomRight.y,
    ];
    return values.every((value) => (value - values.first).abs() < 0.001);
  }

  @override
  Widget buildSurface({
    required BuildContext context,
    required LumenMaterialDefinition material,
    required LumenRenderingContext renderingContext,
    required Widget child,
  }) {
    final materialData = material.extensionData;
    final requestedVariant = materialData is LumenGlassMaterialData
        ? materialData.variant
        : settings.variant;
    final layerScope = LumenGlassRenderScope.maybeOf(context);

    assert(
      layerScope == null ||
          layerScope.requestedVariant == requestedVariant,
      'A LumenGlassLayer uses one glass variant. Keep Regular and Clear '
      'surfaces in separate layers.',
    );

    final effectiveSettings = layerScope?.settings ??
        accessibility.resolve(
          settings.copyWith(
            variant: requestedVariant,
            blurSigma: material.blurSigma ?? settings.blurSigma,
          ),
          highContrast: renderingContext.highContrast,
        );
    final brightness = layerScope?.brightness ?? renderingContext.brightness;
    final radius = material.borderRadius ?? BorderRadius.zero;
    final appearance = LumenGlassAppearance(
      variant: effectiveSettings.variant,
      brightness: brightness,
      tint: material.color == null
          ? const Color(0x00FFFFFF)
          : material.color!.withValues(alpha: material.opacity),
    );

    Widget content = child;
    if (material.border != null) {
      content = DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          border: material.border,
        ),
        child: content,
      );
    }

    return LumenGlassEngineAdapter.buildSurface(
      borderRadius: radius,
      settings: effectiveSettings,
      appearance: appearance,
      brightness: brightness,
      shadows: material.shadows,
      clipContent: material.clipContent,
      child: content,
    );
  }
}

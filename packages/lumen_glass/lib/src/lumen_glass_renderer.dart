import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:lumen_flutter/lumen_flutter.dart';

/// Initial Flutter-native Liquid Glass renderer.
///
/// This first implementation establishes the extension contract and a
/// conservative backdrop-blur/tint treatment. Shader-based refraction,
/// lighting and advanced compositing will be added in subsequent phases.
class LumenGlassRenderer implements LumenSurfaceRenderer {
  const LumenGlassRenderer({
    this.defaultBlurSigma = 18,
    this.defaultTintOpacity = 0.16,
  })  : assert(defaultBlurSigma >= 0),
        assert(defaultTintOpacity >= 0 && defaultTintOpacity <= 1);

  final double defaultBlurSigma;
  final double defaultTintOpacity;

  @override
  String get id => 'lumen_glass';

  @override
  LumenRenderingCapabilities get capabilities => LumenRenderingCapabilities(
        features: const {
          LumenRenderingFeature.backdropBlur,
        },
      );

  @override
  bool canRender(
    LumenMaterialDefinition material,
    LumenRenderingContext context,
  ) {
    return material.type == LumenMaterialType.glass;
  }

  @override
  Widget buildSurface({
    required BuildContext context,
    required LumenMaterialDefinition material,
    required LumenRenderingContext renderingContext,
    required Widget child,
  }) {
    final radius = material.borderRadius ?? BorderRadius.zero;
    final blur = renderingContext.reduceMotion
        ? 0.0
        : (material.blurSigma > 0 ? material.blurSigma : defaultBlurSigma);
    final tint = material.color ??
        (renderingContext.isDark
            ? const Color(0xFF20232B)
            : const Color(0xFFF7F8FC));
    final opacity = material.opacity * defaultTintOpacity;

    Widget surface = DecoratedBox(
      decoration: BoxDecoration(
        color: tint.withOpacity(opacity),
        borderRadius: radius,
        border: material.border ??
            Border.all(
              color: (renderingContext.isDark
                      ? const Color(0xFFFFFFFF)
                      : const Color(0xFF20232B))
                  .withOpacity(renderingContext.isDark ? 0.18 : 0.10),
            ),
        boxShadow: material.shadows,
      ),
      child: child,
    );

    if (material.clipContent) {
      surface = ClipRRect(borderRadius: radius, child: surface);
    }

    if (blur == 0) return surface;

    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: surface,
      ),
    );
  }
}

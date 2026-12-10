import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:lumen_flutter/lumen_flutter.dart';

import 'lighting/lumen_glass_lighting.dart';

/// Flutter-native Liquid Glass surface renderer.
///
/// The initial engine uses backdrop filtering, tint, edge highlights and
/// depth shadows. Shader-driven refraction and environment lighting are not
/// advertised until their GPU pipeline is implemented and validated.
class LumenGlassRenderer implements LumenSurfaceRenderer {
  const LumenGlassRenderer({
    this.lighting = const LumenGlassLighting(),
  });

  final LumenGlassLighting lighting;

  @override
  String get id => 'lumen_glass';

  @override
  LumenRenderingCapabilities get capabilities => LumenRenderingCapabilities(
        features: const {
          LumenRenderingFeature.backdropBlur,
          LumenRenderingFeature.lighting,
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
    final blur = material.blurSigma ?? 18;
    final tint = material.color ??
        (renderingContext.isDark
            ? const Color(0xFF20232B)
            : const Color(0xFFF7F8FC));
    final border = material.border ?? lighting.createHighlightBorder();
    final shadows = material.shadows.isEmpty
        ? lighting.createShadows()
        : material.shadows;

    Widget surface = DecoratedBox(
      decoration: BoxDecoration(
        color: tint.withOpacity(material.opacity),
        borderRadius: radius,
        border: border,
        boxShadow: shadows,
      ),
      child: child,
    );

    if (blur == 0) {
      return material.clipContent
          ? ClipRRect(borderRadius: radius, child: surface)
          : surface;
    }

    final filtered = BackdropFilter(
      filter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
      child: surface,
    );
    return material.clipContent
        ? ClipRRect(borderRadius: radius, child: filtered)
        : ClipRect(child: filtered);
  }
}

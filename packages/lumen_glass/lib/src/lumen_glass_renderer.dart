import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:lumen_flutter/lumen_flutter.dart';

import 'lighting/lumen_glass_lighting.dart';
import 'shaders/lumen_glass_edge_highlight_painter.dart';
import 'shaders/lumen_glass_shader_library.dart';

/// Flutter-native Liquid Glass surface renderer.
///
/// The renderer uses backdrop filtering for frosting and an asynchronously
/// loaded fragment shader for subtle edge illumination. If shader loading
/// fails or is not yet complete, the ordinary Flutter surface remains visible.
class LumenGlassRenderer implements LumenSurfaceRenderer {
  const LumenGlassRenderer({
    this.lighting = const LumenGlassLighting(),
    this.shaderLibrary = const LumenGlassShaderLibrary(),
  });

  final LumenGlassLighting lighting;
  final LumenGlassShaderLibrary shaderLibrary;

  @override
  String get id => 'lumen_glass';

  @override
  LumenRenderingCapabilities get capabilities {
    final features = <LumenRenderingFeature>{
      LumenRenderingFeature.backdropBlur,
      LumenRenderingFeature.lighting,
    };
    if (shaderLibrary.isLoaded(shaderLibrary.edgeHighlightAsset)) {
      features.add(LumenRenderingFeature.shaders);
    }
    return LumenRenderingCapabilities(features: features);
  }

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
      surface = material.clipContent
          ? ClipRRect(borderRadius: radius, child: surface)
          : surface;
    } else {
      final filtered = BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: surface,
      );
      surface = material.clipContent
          ? ClipRRect(borderRadius: radius, child: filtered)
          : ClipRect(child: filtered);
    }

    if (lighting.highlightOpacity == 0) return surface;

    return FutureBuilder<ui.FragmentProgram>(
      future: shaderLibrary.loadEdgeHighlight(),
      builder: (context, snapshot) {
        final program = snapshot.data;
        if (program == null) return surface;

        return CustomPaint(
          foregroundPainter: LumenGlassEdgeHighlightPainter(
            program: program,
            devicePixelRatio: renderingContext.devicePixelRatio,
            intensity: lighting.highlightOpacity,
          ),
          child: surface,
        );
      },
    );
  }
}

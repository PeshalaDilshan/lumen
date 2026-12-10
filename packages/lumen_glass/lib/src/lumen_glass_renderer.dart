import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:lumen_flutter/lumen_flutter.dart';

import 'compositing/lumen_glass_compositing.dart';
import 'lighting/lumen_glass_lighting.dart';
import 'refraction/lumen_glass_refraction.dart';
import 'refraction/lumen_glass_refraction_filter.dart';
import 'shaders/lumen_glass_edge_highlight_painter.dart';
import 'shaders/lumen_glass_shader_library.dart';

/// Flutter-native Liquid Glass surface renderer.
class LumenGlassRenderer implements LumenSurfaceRenderer {
  const LumenGlassRenderer({
    this.lighting = const LumenGlassLighting(),
    this.refraction = const LumenGlassRefraction(),
    this.compositing = const LumenGlassCompositing(),
    this.shaderLibrary = const LumenGlassShaderLibrary(),
  });

  final LumenGlassLighting lighting;
  final LumenGlassRefraction refraction;
  final LumenGlassCompositing compositing;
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
    if (refraction.isEnabled &&
        ui.ImageFilter.isShaderFilterSupported &&
        shaderLibrary.isLoaded(shaderLibrary.refractionAsset)) {
      features.add(LumenRenderingFeature.refraction);
    }
    if (compositing.backdropBlendMode != BlendMode.srcOver) {
      features.add(LumenRenderingFeature.advancedCompositing);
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
    final blur = material.blurSigma ?? 18;
    final tint = material.color ??
        (renderingContext.isDark
            ? const Color(0xFF20232B)
            : const Color(0xFFF7F8FC));
    final border = material.border ?? lighting.createHighlightBorder();
    final shadows =
        material.shadows.isEmpty ? lighting.createShadows() : material.shadows;

    Widget surface = DecoratedBox(
      decoration: BoxDecoration(
        color: tint.withOpacity(material.opacity),
        borderRadius: radius,
        border: border,
        boxShadow: shadows,
      ),
      child: child,
    );

    if (material.clipContent) {
      surface = ClipRRect(borderRadius: radius, child: surface);
    } else if (blur > 0 || refraction.isEnabled) {
      surface = ClipRect(child: surface);
    }

    surface = _withDirectionalHighlight(surface);

    if (!refraction.isEnabled) {
      return _withBlur(surface, blur);
    }

    return FutureBuilder<ui.FragmentProgram>(
      future: shaderLibrary.loadRefraction(),
      builder: (context, snapshot) {
        final program = snapshot.data;
        if (program == null || !ui.ImageFilter.isShaderFilterSupported) {
          return _withBlur(surface, blur);
        }
        return LumenGlassRefractionFilter(
          program: program,
          refraction: refraction,
          blurSigma: blur,
          compositing: compositing,
          child: surface,
        );
      },
    );
  }

  Widget _withBlur(Widget child, double blur) {
    if (blur <= 0) return child;
    return BackdropFilter(
      filter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
      blendMode: compositing.backdropBlendMode,
      child: child,
    );
  }

  Widget _withDirectionalHighlight(Widget child) {
    if (lighting.highlightOpacity == 0) return child;
    return FutureBuilder<ui.FragmentProgram>(
      future: shaderLibrary.loadEdgeHighlight(),
      builder: (context, snapshot) {
        final program = snapshot.data;
        if (program == null) return child;
        return CustomPaint(
          foregroundPainter: LumenGlassEdgeHighlightPainter(
            program: program,
            intensity: lighting.highlightOpacity,
            lightDirection: lighting.lightDirection,
            highlightColor: lighting.highlightColor,
            edgeWidth: lighting.edgeWidth,
          ),
          child: child,
        );
      },
    );
  }
}

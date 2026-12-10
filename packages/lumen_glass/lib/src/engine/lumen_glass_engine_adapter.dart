import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/widgets.dart';
import 'package:meta/meta.dart';

import '../materials/lumen_glass_appearance.dart';
import '../materials/lumen_glass_settings.dart';
import 'liquid_glass_renderer.dart' as engine;
import 'src/internal/flutter_gpu_geometry_renderer.dart' as gpu_renderer;
import 'src/shaders.dart' as shader_keys;

/// Private boundary between Lumen's public glass API and the vendored engine.
///
/// Only this adapter translates Lumen configuration into engine types.
@internal
abstract final class LumenGlassEngineAdapter {
  static bool get supportsNativeRefraction =>
      !kIsWeb &&
      ui.ImageFilter.isShaderFilterSupported &&
      gpu_renderer.FlutterGpuGeometryRenderer.hasCachedResources(
        shader_keys.ShaderKeys.gpuGeometryShaderBundle,
      );

  static Widget buildSurface({
    required Widget child,
    required BorderRadius borderRadius,
    required LumenGlassSettings settings,
    required LumenGlassAppearance appearance,
    required Brightness brightness,
    required List<BoxShadow> shadows,
    required bool clipContent,
  }) {
    return engine.LiquidGlass.auto(
      shape: engine.LiquidRoundedSuperellipse(
        borderRadius: _uniformCornerRadius(borderRadius),
      ),
      settings: _toEngineSettings(settings, brightness),
      appearance: _toEngineAppearance(appearance, brightness),
      shadows: shadows,
      clipBehavior: clipContent ? Clip.hardEdge : Clip.none,
      child: child,
    );
  }

  static Widget buildLayer({
    required Widget child,
    required LumenGlassSettings settings,
    required LumenGlassAppearance appearance,
    required Brightness brightness,
    required bool forceFallback,
    required bool useBackdropGroup,
  }) {
    return engine.LiquidGlassLayer(
      settings: _toEngineSettings(settings, brightness),
      defaultAppearance: _toEngineAppearance(appearance, brightness),
      fake: forceFallback,
      useBackdropGroup: useBackdropGroup,
      child: child,
    );
  }

  static Widget buildInteraction({
    required Widget child,
    required double interactionScale,
    required double stretch,
    required double resistance,
  }) {
    return engine.LiquidStretch(
      interactionScale: interactionScale,
      stretch: stretch,
      resistance: resistance,
      child: child,
    );
  }

  static Widget buildBlendGroup({
    required Widget child,
    required double blend,
  }) {
    return engine.LiquidGlassBlendGroup(blend: blend, child: child);
  }

  static Widget buildCapture({
    required Widget child,
    required EdgeInsets? bleed,
  }) {
    return engine.LiquidGlassCapture(bleed: bleed, child: child);
  }

  static Widget buildVisibility({
    required Widget child,
    required double visibility,
  }) {
    return engine.LiquidGlassVisibility(
      visibility: visibility,
      child: child,
    );
  }

  static Future<void> precache() => engine.LiquidGlass.precache();

  /// The GPU geometry model uses Apple's continuous uniform superellipse.
  /// Fail loudly in debug when callers request a shape the renderer cannot
  /// represent instead of silently dropping three corner radii.
  static double _uniformCornerRadius(BorderRadius radius) {
    final values = <double>[
      radius.topLeft.x,
      radius.topLeft.y,
      radius.topRight.x,
      radius.topRight.y,
      radius.bottomLeft.x,
      radius.bottomLeft.y,
      radius.bottomRight.x,
      radius.bottomRight.y,
    ];
    assert(
      values.every((value) => (value - values.first).abs() < 0.001),
      'Lumen Glass currently supports uniform circular corner radii. '
      'Use BorderRadius.circular(...) for continuous superellipse geometry.',
    );
    return values.first;
  }

  static engine.LiquidGlassSettings _toEngineSettings(
    LumenGlassSettings settings,
    Brightness brightness,
  ) {
    final base = switch (settings.variant) {
      LumenGlassVariant.regular => engine.LiquidGlassSettings.ios27Regular(
          brightness: brightness,
          frost: settings.blurSigma,
          tintAmount: settings.tintAmount ?? 0,
        ),
      LumenGlassVariant.clear => engine.LiquidGlassSettings.ios27Clear(
          frost: settings.blurSigma,
          tintAmount: settings.tintAmount ?? 0,
        ),
    };

    return base.copyWith(
      refractionHeight: settings.refractionHeight,
      refractionAmount: settings.refractionAmount,
      refractionFitsShape: settings.refractionFitsShape,
      backdropShrink: settings.backdropShrink,
      frost: settings.blurSigma,
      dispersion: settings.dispersion,
      highlight: settings.highlight,
      contourStrength: settings.contourStrength,
      contourDirectionality: settings.contourDirectionality,
      bevelShadowStrength: settings.bevelShadowStrength,
      tintAmount: settings.tintAmount,
    );
  }

  static engine.LiquidGlassAppearance _toEngineAppearance(
    LumenGlassAppearance appearance,
    Brightness brightness,
  ) {
    final effectiveBrightness = appearance.brightness ?? brightness;
    final colorModel = switch (appearance.variant) {
      LumenGlassVariant.regular =>
        engine.LiquidGlassColorModel.ios27(brightness: effectiveBrightness),
      LumenGlassVariant.clear => const engine.LiquidGlassColorModel.ios27Clear(),
    };

    return engine.LiquidGlassAppearance(
      tint: appearance.tint,
      visibility: appearance.visibility,
      colorModel: colorModel,
    );
  }
}

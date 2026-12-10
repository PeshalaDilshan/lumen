import 'package:flutter/painting.dart';
import 'package:flutter/widgets.dart';
import 'package:meta/meta.dart';

import '../materials/lumen_glass_appearance.dart';
import '../materials/lumen_glass_settings.dart';
import 'liquid_glass_renderer.dart' as engine;

/// Private boundary between Lumen's public glass API and the vendored engine.
///
/// Only this adapter should translate Lumen configuration into engine types.
/// Keeping the translation here allows the rendering implementation to be
/// replaced without changing Lumen components or application code.
@internal
abstract final class LumenGlassEngineAdapter {
  static Widget buildSurface({
    required Widget child,
    required BorderRadius borderRadius,
    required LumenGlassSettings settings,
    required LumenGlassAppearance appearance,
    required List<BoxShadow> shadows,
    required bool clipContent,
  }) {
    return engine.LiquidGlass.auto(
      shape: engine.LiquidRoundedRectangle(
        borderRadius: borderRadius.topLeft.x,
      ),
      settings: _toEngineSettings(settings),
      appearance: _toEngineAppearance(appearance),
      shadows: shadows,
      clipBehavior: clipContent ? Clip.hardEdge : Clip.none,
      child: child,
    );
  }

  static Widget buildLayer({
    required Widget child,
    required LumenGlassSettings settings,
    required LumenGlassAppearance? appearance,
    required bool forceFallback,
    required bool useBackdropGroup,
  }) {
    return engine.LiquidGlassLayer(
      settings: _toEngineSettings(settings),
      defaultAppearance: _toEngineAppearance(appearance),
      fake: forceFallback,
      useBackdropGroup: useBackdropGroup,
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

  static engine.LiquidGlassSettings _toEngineSettings(
    LumenGlassSettings settings,
  ) {
    return engine.LiquidGlassSettings(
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

  static engine.LiquidGlassAppearance? _toEngineAppearance(
    LumenGlassAppearance? appearance,
  ) {
    if (appearance == null) return null;
    return engine.LiquidGlassAppearance(
      tint: appearance.tint,
      visibility: appearance.visibility,
    );
  }
}

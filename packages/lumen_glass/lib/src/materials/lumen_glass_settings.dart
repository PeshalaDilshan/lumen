import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// Optical and rendering settings shared by a Lumen Glass layer.
///
/// A null [blurSigma] keeps the engine's device-aware default blur behavior.
/// Set an explicit value only when the design needs a fixed blur radius.
@immutable
final class LumenGlassSettings {
  const LumenGlassSettings({
    this.refractionHeight = 20,
    this.refractionAmount = 60,
    this.refractionFitsShape = true,
    this.backdropShrink = 0,
    this.blurSigma,
    this.dispersion = 0,
    this.highlight = 0.6,
    this.contourStrength = 0.43,
    this.contourDirectionality = 0.77,
    this.bevelShadowStrength = 0.036,
    this.tintAmount = 0,
  })  : assert(refractionHeight >= 0),
        assert(refractionAmount >= 0),
        assert(backdropShrink >= 0 && backdropShrink <= 0.75),
        assert(blurSigma == null || blurSigma >= 0),
        assert(highlight >= 0 && highlight <= 1),
        assert(contourStrength >= 0 && contourStrength <= 1),
        assert(contourDirectionality >= 0 && contourDirectionality <= 1),
        assert(bevelShadowStrength >= 0 && bevelShadowStrength <= 1),
        assert(tintAmount >= 0 && tintAmount <= 1);

  /// Width of the refracting bevel in logical pixels.
  final double refractionHeight;

  /// Maximum backdrop displacement at the glass edge, in logical pixels.
  /// Zero disables geometric refraction.
  final double refractionAmount;

  /// Shrinks the lens to fit small shapes.
  final bool refractionFitsShape;

  /// Scales the captured backdrop around the layer's center.
  final double backdropShrink;

  /// Backdrop blur sigma in logical pixels. Null selects the adaptive default.
  final double? blurSigma;

  /// RGB dispersion at the refracting edge. Zero is less expensive to render.
  final double dispersion;

  /// Strength of the glass glint.
  final double highlight;

  /// Strength of the dark edge contour.
  final double contourStrength;

  /// Concentrates the contour where the glint fades.
  final double contourDirectionality;

  /// Strength of the inner bevel shadow.
  final double bevelShadowStrength;

  /// Neutral tint intensity, from clear to tinted.
  final double tintAmount;
}

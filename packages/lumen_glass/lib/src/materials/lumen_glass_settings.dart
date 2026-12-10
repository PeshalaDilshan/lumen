import 'package:flutter/foundation.dart';

import 'lumen_glass_appearance.dart';

/// Renderer-independent optical settings for a Lumen Glass layer.
///
/// Null optical values inherit the selected variant's fitted defaults. This
/// keeps Regular and Clear profiles internally coherent while still allowing
/// applications to override individual parameters.
@immutable
final class LumenGlassSettings {
  const LumenGlassSettings({
    this.variant = LumenGlassVariant.regular,
    this.refractionHeight,
    this.refractionAmount,
    this.refractionFitsShape,
    this.backdropShrink,
    this.blurSigma,
    this.dispersion,
    this.highlight,
    this.contourStrength,
    this.contourDirectionality,
    this.bevelShadowStrength,
    this.tintAmount,
  })  : assert(refractionHeight == null || refractionHeight >= 0),
        assert(refractionAmount == null || refractionAmount >= 0),
        assert(backdropShrink == null ||
            (backdropShrink >= 0 && backdropShrink <= 0.75)),
        assert(blurSigma == null || blurSigma >= 0),
        assert(highlight == null || (highlight >= 0 && highlight <= 1)),
        assert(contourStrength == null ||
            (contourStrength >= 0 && contourStrength <= 1)),
        assert(contourDirectionality == null ||
            (contourDirectionality >= 0 && contourDirectionality <= 1)),
        assert(bevelShadowStrength == null ||
            (bevelShadowStrength >= 0 && bevelShadowStrength <= 1)),
        assert(tintAmount == null || (tintAmount >= 0 && tintAmount <= 1));

  /// Apple-inspired Regular or Clear optical profile.
  ///
  /// Every glass shape inside one `LumenGlassLayer` must use the same variant.
  final LumenGlassVariant variant;

  /// Width of the refracting bevel in logical pixels.
  final double? refractionHeight;

  /// Maximum backdrop displacement at the glass edge, in logical pixels.
  /// Zero disables geometric refraction.
  final double? refractionAmount;

  /// Whether the lens scales to fit small shapes.
  final bool? refractionFitsShape;

  /// Scales the captured backdrop around the layer's center.
  final double? backdropShrink;

  /// Backdrop blur sigma in logical pixels. Null uses the adaptive profile.
  final double? blurSigma;

  /// RGB channel dispersion at the refracting edge. Zero is less expensive.
  final double? dispersion;

  /// Strength of the geometry-aware glint.
  final double? highlight;

  /// Strength of the dark edge contour.
  final double? contourStrength;

  /// Concentrates the contour where the glint fades.
  final double? contourDirectionality;

  /// Strength of the inner bevel shadow.
  final double? bevelShadowStrength;

  /// Tint profile amount from clear to tinted.
  final double? tintAmount;

  LumenGlassSettings copyWith({
    LumenGlassVariant? variant,
    double? refractionHeight,
    double? refractionAmount,
    bool? refractionFitsShape,
    double? backdropShrink,
    double? blurSigma,
    double? dispersion,
    double? highlight,
    double? contourStrength,
    double? contourDirectionality,
    double? bevelShadowStrength,
    double? tintAmount,
    bool clearRefractionHeight = false,
    bool clearRefractionAmount = false,
    bool clearRefractionFitsShape = false,
    bool clearBackdropShrink = false,
    bool clearBlurSigma = false,
    bool clearDispersion = false,
    bool clearHighlight = false,
    bool clearContourStrength = false,
    bool clearContourDirectionality = false,
    bool clearBevelShadowStrength = false,
    bool clearTintAmount = false,
  }) {
    return LumenGlassSettings(
      variant: variant ?? this.variant,
      refractionHeight: clearRefractionHeight ? null : refractionHeight ?? this.refractionHeight,
      refractionAmount: clearRefractionAmount ? null : refractionAmount ?? this.refractionAmount,
      refractionFitsShape: clearRefractionFitsShape ? null : refractionFitsShape ?? this.refractionFitsShape,
      backdropShrink: clearBackdropShrink ? null : backdropShrink ?? this.backdropShrink,
      blurSigma: clearBlurSigma ? null : blurSigma ?? this.blurSigma,
      dispersion: clearDispersion ? null : dispersion ?? this.dispersion,
      highlight: clearHighlight ? null : highlight ?? this.highlight,
      contourStrength: clearContourStrength ? null : contourStrength ?? this.contourStrength,
      contourDirectionality: clearContourDirectionality ? null : contourDirectionality ?? this.contourDirectionality,
      bevelShadowStrength: clearBevelShadowStrength ? null : bevelShadowStrength ?? this.bevelShadowStrength,
      tintAmount: clearTintAmount ? null : tintAmount ?? this.tintAmount,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LumenGlassSettings &&
          variant == other.variant &&
          refractionHeight == other.refractionHeight &&
          refractionAmount == other.refractionAmount &&
          refractionFitsShape == other.refractionFitsShape &&
          backdropShrink == other.backdropShrink &&
          blurSigma == other.blurSigma &&
          dispersion == other.dispersion &&
          highlight == other.highlight &&
          contourStrength == other.contourStrength &&
          contourDirectionality == other.contourDirectionality &&
          bevelShadowStrength == other.bevelShadowStrength &&
          tintAmount == other.tintAmount;

  @override
  int get hashCode => Object.hash(
        variant,
        refractionHeight,
        refractionAmount,
        refractionFitsShape,
        backdropShrink,
        blurSigma,
        dispersion,
        highlight,
        contourStrength,
        contourDirectionality,
        bevelShadowStrength,
        tintAmount,
      );
}

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// Describes the visual material used by a Lumen surface.
///
/// This is a rendering-neutral value object. Rendering extensions may interpret
/// its properties using their own capabilities without changing component APIs.
@immutable
class LumenMaterialDefinition {
  const LumenMaterialDefinition({
    this.color,
    this.opacity = 1,
    this.blurSigma = 0,
    this.elevation = 0,
    this.borderColor,
    this.borderWidth = 0,
  })  : assert(opacity >= 0 && opacity <= 1),
        assert(blurSigma >= 0),
        assert(elevation >= 0),
        assert(borderWidth >= 0);

  /// Optional material tint. When omitted, the active theme surface is used.
  final Color? color;

  /// Opacity applied to the material tint.
  final double opacity;

  /// Requested backdrop blur in logical pixels.
  ///
  /// Renderers that do not support backdrop filtering may ignore this value.
  final double blurSigma;

  /// Requested surface elevation in logical pixels.
  final double elevation;

  /// Optional outline color.
  final Color? borderColor;

  /// Outline width in logical pixels.
  final double borderWidth;

  /// Creates a copy with selected material properties replaced.
  LumenMaterialDefinition copyWith({
    Color? color,
    double? opacity,
    double? blurSigma,
    double? elevation,
    Color? borderColor,
    double? borderWidth,
  }) {
    return LumenMaterialDefinition(
      color: color ?? this.color,
      opacity: opacity ?? this.opacity,
      blurSigma: blurSigma ?? this.blurSigma,
      elevation: elevation ?? this.elevation,
      borderColor: borderColor ?? this.borderColor,
      borderWidth: borderWidth ?? this.borderWidth,
    );
  }

  /// A standard opaque surface.
  const LumenMaterialDefinition.solid({
    Color? color,
    Color? borderColor,
    double borderWidth = 0,
    double elevation = 0,
  }) : this(
          color: color,
          borderColor: borderColor,
          borderWidth: borderWidth,
          elevation: elevation,
        );

  /// A translucent surface that can be enhanced by capable renderers.
  const LumenMaterialDefinition.translucent({
    Color? color,
    double opacity = 0.72,
    double blurSigma = 16,
    Color? borderColor,
    double borderWidth = 1,
    double elevation = 0,
  }) : this(
          color: color,
          opacity: opacity,
          blurSigma: blurSigma,
          borderColor: borderColor,
          borderWidth: borderWidth,
          elevation: elevation,
        );
}

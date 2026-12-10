import 'package:flutter/painting.dart';

/// Describes the visual material requested by a Lumen component.
///
/// Core owns this neutral description. Optional rendering packages interpret
/// specialized material types without introducing dependencies into core.
enum LumenMaterialType {
  /// An ordinary opaque or translucent surface rendered by core.
  solid,

  /// A surface that allows background content to remain partially visible.
  translucent,

  /// A surface intended for a specialized glass renderer.
  glass,
}

/// Immutable, renderer-agnostic material configuration.
class LumenMaterialDefinition {
  const LumenMaterialDefinition({
    this.type = LumenMaterialType.solid,
    this.color,
    this.opacity = 1,
    this.blurSigma,
    this.elevation = 0,
    this.borderRadius,
    this.border,
    this.shadows = const <BoxShadow>[],
    this.clipContent = true,
  })  : assert(opacity >= 0 && opacity <= 1),
        assert(blurSigma == null || blurSigma >= 0),
        assert(elevation >= 0);

  final LumenMaterialType type;
  final Color? color;
  final double opacity;

  /// Backdrop blur amount. Null delegates to the active renderer's default;
  /// zero explicitly disables blur.
  final double? blurSigma;

  final double elevation;
  final BorderRadius? borderRadius;
  final Border? border;
  final List<BoxShadow> shadows;
  final bool clipContent;

  LumenMaterialDefinition copyWith({
    LumenMaterialType? type,
    Color? color,
    double? opacity,
    double? blurSigma,
    double? elevation,
    BorderRadius? borderRadius,
    Border? border,
    List<BoxShadow>? shadows,
    bool? clipContent,
  }) {
    return LumenMaterialDefinition(
      type: type ?? this.type,
      color: color ?? this.color,
      opacity: opacity ?? this.opacity,
      blurSigma: blurSigma ?? this.blurSigma,
      elevation: elevation ?? this.elevation,
      borderRadius: borderRadius ?? this.borderRadius,
      border: border ?? this.border,
      shadows: shadows ?? this.shadows,
      clipContent: clipContent ?? this.clipContent,
    );
  }
}

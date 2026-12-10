import 'package:flutter/painting.dart';
import 'package:lumen_flutter/lumen_flutter.dart';

/// Reusable Liquid Glass material configuration and presets.
///
/// Convert a preset to [LumenMaterialDefinition] and pass it to an existing
/// Lumen component. The component API remains owned by lumen_flutter.
class LumenGlassMaterial {
  const LumenGlassMaterial({
    this.tint = const Color(0xFFF7F8FC),
    this.tintOpacity = 0.18,
    this.blurSigma = 18,
    this.borderColor = const Color(0xFFFFFFFF),
    this.borderOpacity = 0.22,
    this.borderRadius,
    this.shadows = const <BoxShadow>[],
    this.clipContent = true,
  })  : assert(tintOpacity >= 0 && tintOpacity <= 1),
        assert(blurSigma >= 0),
        assert(borderOpacity >= 0 && borderOpacity <= 1);

  /// Balanced translucent material for general surfaces.
  static const regular = LumenGlassMaterial();

  /// Stronger frosting for prominent surfaces and overlays.
  static const frosted = LumenGlassMaterial(
    tintOpacity: 0.30,
    blurSigma: 28,
    borderOpacity: 0.28,
  );

  /// Subtle glass with less tint and blur.
  static const clear = LumenGlassMaterial(
    tintOpacity: 0.10,
    blurSigma: 12,
    borderOpacity: 0.16,
  );

  /// Dark glass material suitable for dark visual environments.
  static const dark = LumenGlassMaterial(
    tint: Color(0xFF20232B),
    tintOpacity: 0.28,
    blurSigma: 20,
    borderColor: Color(0xFFFFFFFF),
    borderOpacity: 0.16,
  );

  final Color tint;
  final double tintOpacity;
  final double blurSigma;
  final Color borderColor;
  final double borderOpacity;
  final BorderRadius? borderRadius;
  final List<BoxShadow> shadows;
  final bool clipContent;

  LumenMaterialDefinition toDefinition({
    BorderRadius? borderRadius,
  }) {
    return LumenMaterialDefinition(
      type: LumenMaterialType.glass,
      color: tint,
      opacity: tintOpacity,
      blurSigma: blurSigma,
      borderRadius: borderRadius ?? this.borderRadius,
      border: Border.all(
        color: borderColor.withOpacity(borderOpacity),
      ),
      shadows: shadows,
      clipContent: clipContent,
    );
  }
}

import 'package:flutter/painting.dart';

/// Directional lighting and depth cues for Liquid Glass surfaces.
class LumenGlassLighting {
  const LumenGlassLighting({
    this.highlightColor = const Color(0xFFFFFFFF),
    this.highlightOpacity = 0.22,
    this.lightDirection = const Offset(-0.55, -0.84),
    this.edgeWidth = 0.035,
    this.shadowColor = const Color(0xFF000000),
    this.shadowOpacity = 0.10,
    this.shadowBlurRadius = 20,
    this.shadowOffset = const Offset(0, 8),
  })  : assert(highlightOpacity >= 0 && highlightOpacity <= 1),
        assert(lightDirection.dx != 0 || lightDirection.dy != 0),
        assert(edgeWidth > 0 && edgeWidth <= 0.5),
        assert(shadowOpacity >= 0 && shadowOpacity <= 1),
        assert(shadowBlurRadius >= 0);

  final Color highlightColor;
  final double highlightOpacity;
  /// Normalized direction from which the key light appears to hit the glass.
  final Offset lightDirection;
  /// Width of the illuminated rim as a fraction of the surface dimensions.
  final double edgeWidth;
  final Color shadowColor;
  final double shadowOpacity;
  final double shadowBlurRadius;
  final Offset shadowOffset;

  Border createHighlightBorder() => Border.all(
        color: highlightColor.withOpacity(highlightOpacity),
      );

  List<BoxShadow> createShadows() {
    if (shadowOpacity == 0 || shadowBlurRadius == 0) {
      return const <BoxShadow>[];
    }
    return [
      BoxShadow(
        color: shadowColor.withOpacity(shadowOpacity),
        blurRadius: shadowBlurRadius,
        offset: shadowOffset,
      ),
    ];
  }
}

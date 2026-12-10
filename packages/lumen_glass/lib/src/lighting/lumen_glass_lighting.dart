import 'package:flutter/painting.dart';

/// Configurable edge lighting and depth cues for Liquid Glass surfaces.
///
/// These values currently drive the renderer's highlight border and shadow.
/// Dynamic environment-aware lighting is reserved for the shader pipeline.
class LumenGlassLighting {
  const LumenGlassLighting({
    this.highlightColor = const Color(0xFFFFFFFF),
    this.highlightOpacity = 0.22,
    this.shadowColor = const Color(0xFF000000),
    this.shadowOpacity = 0.10,
    this.shadowBlurRadius = 20,
    this.shadowOffset = const Offset(0, 8),
  })  : assert(highlightOpacity >= 0 && highlightOpacity <= 1),
        assert(shadowOpacity >= 0 && shadowOpacity <= 1),
        assert(shadowBlurRadius >= 0);

  final Color highlightColor;
  final double highlightOpacity;
  final Color shadowColor;
  final double shadowOpacity;
  final double shadowBlurRadius;
  final Offset shadowOffset;

  Border createHighlightBorder() {
    return Border.all(
      color: highlightColor.withOpacity(highlightOpacity),
    );
  }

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

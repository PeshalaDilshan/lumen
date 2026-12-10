import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';

/// Paints a subtle shader-driven highlight along the glass surface edges.
class LumenGlassEdgeHighlightPainter extends CustomPainter {
  LumenGlassEdgeHighlightPainter({
    required this.program,
    required this.devicePixelRatio,
    required this.intensity,
    this.edgeWidth = 0.035,
  }) : assert(devicePixelRatio > 0),
       assert(intensity >= 0 && intensity <= 1),
       assert(edgeWidth > 0 && edgeWidth <= 0.5);

  final ui.FragmentProgram program;
  final double devicePixelRatio;
  final double intensity;
  final double edgeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || intensity == 0) return;

    final shader = program.fragmentShader();
    try {
      shader
        ..setFloat(0, size.width * devicePixelRatio)
        ..setFloat(1, size.height * devicePixelRatio)
        ..setFloat(2, intensity)
        ..setFloat(3, edgeWidth);

      canvas.drawRect(
        Offset.zero & size,
        Paint()..shader = shader,
      );
    } finally {
      shader.dispose();
    }
  }

  @override
  bool shouldRepaint(covariant LumenGlassEdgeHighlightPainter oldDelegate) {
    return oldDelegate.program != program ||
        oldDelegate.devicePixelRatio != devicePixelRatio ||
        oldDelegate.intensity != intensity ||
        oldDelegate.edgeWidth != edgeWidth;
  }
}

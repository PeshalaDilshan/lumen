import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';

/// Paints a subtle shader-driven highlight along the glass surface edges.
class LumenGlassEdgeHighlightPainter extends CustomPainter {
  LumenGlassEdgeHighlightPainter({
    required this.program,
    required this.intensity,
    this.edgeWidth = 0.035,
  })  : assert(intensity >= 0 && intensity <= 1),
        assert(edgeWidth > 0 && edgeWidth <= 0.5);

  final ui.FragmentProgram program;
  final double intensity;
  final double edgeWidth;

  @override
  void paint(ui.Canvas canvas, ui.Size size) {
    if (size.isEmpty || intensity == 0) return;

    final shader = program.fragmentShader();
    try {
      // FlutterFragCoord returns local canvas coordinates, so uniforms use
      // the CustomPaint's logical dimensions rather than physical pixels.
      shader
        ..setFloat(0, size.width)
        ..setFloat(1, size.height)
        ..setFloat(2, intensity)
        ..setFloat(3, edgeWidth);

      canvas.drawRect(
        ui.Offset.zero & size,
        ui.Paint()..shader = shader,
      );
    } finally {
      shader.dispose();
    }
  }

  @override
  bool shouldRepaint(covariant LumenGlassEdgeHighlightPainter oldDelegate) {
    return oldDelegate.program != program ||
        oldDelegate.intensity != intensity ||
        oldDelegate.edgeWidth != edgeWidth;
  }
}

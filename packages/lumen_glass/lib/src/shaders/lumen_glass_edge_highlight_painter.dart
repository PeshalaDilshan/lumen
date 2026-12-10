import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';

/// Paints directional, shader-driven highlights along a glass surface's rim.
class LumenGlassEdgeHighlightPainter extends CustomPainter {
  LumenGlassEdgeHighlightPainter({
    required this.program,
    required this.intensity,
    required this.lightDirection,
    required this.highlightColor,
    this.edgeWidth = 0.035,
  })  : assert(intensity >= 0 && intensity <= 1),
        assert(edgeWidth > 0 && edgeWidth <= 0.5);

  final ui.FragmentProgram program;
  final double intensity;
  final ui.Offset lightDirection;
  final ui.Color highlightColor;
  final double edgeWidth;

  @override
  void paint(ui.Canvas canvas, ui.Size size) {
    if (size.isEmpty || intensity == 0) return;
    final shader = program.fragmentShader();
    try {
      shader
        ..setFloat(0, size.width)
        ..setFloat(1, size.height)
        ..setFloat(2, intensity)
        ..setFloat(3, edgeWidth)
        ..setFloat(4, lightDirection.dx)
        ..setFloat(5, lightDirection.dy)
        ..setFloat(6, highlightColor.red / 255.0)
        ..setFloat(7, highlightColor.green / 255.0)
        ..setFloat(8, highlightColor.blue / 255.0);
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
        oldDelegate.lightDirection != lightDirection ||
        oldDelegate.highlightColor != highlightColor ||
        oldDelegate.edgeWidth != edgeWidth;
  }
}

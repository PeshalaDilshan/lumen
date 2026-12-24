import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../foundation/lumen_theme.dart';

/// A compact determinate progress indicator drawn as a circular ring.
class LumenProgressRing extends StatelessWidget {
  const LumenProgressRing({
    required this.value,
    required this.semanticLabel,
    this.size = 40,
    this.strokeWidth = 4,
    super.key,
  })  : assert(value >= 0 && value <= 1),
        assert(size > 0),
        assert(strokeWidth > 0 && strokeWidth < size);

  final double value;
  final String semanticLabel;
  final double size;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    return Semantics(
      container: true,
      label: semanticLabel,
      value: '${(value * 100).round()}%',
      child: ExcludeSemantics(
        child: SizedBox.square(
          dimension: size,
          child: CustomPaint(
            painter: _LumenProgressRingPainter(
              trackColor: theme.colors.muted,
              valueColor: theme.colors.primary,
              value: value,
              strokeWidth: strokeWidth,
            ),
          ),
        ),
      ),
    );
  }
}

class _LumenProgressRingPainter extends CustomPainter {
  const _LumenProgressRingPainter({
    required this.trackColor,
    required this.valueColor,
    required this.value,
    required this.strokeWidth,
  });

  final Color trackColor;
  final Color valueColor;
  final double value;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final inset = strokeWidth / 2;
    final bounds = Offset.zero & size;
    final rect = bounds.deflate(inset);
    final center = rect.center;
    final radius = rect.shortestSide / 2;
    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    final valuePaint = Paint()
      ..color = valueColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);
    if (value > 0) {
      canvas.drawArc(
        rect,
        -math.pi / 2,
        value * math.pi * 2,
        false,
        valuePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _LumenProgressRingPainter oldDelegate) {
    return trackColor != oldDelegate.trackColor ||
        valueColor != oldDelegate.valueColor ||
        value != oldDelegate.value ||
        strokeWidth != oldDelegate.strokeWidth;
  }
}

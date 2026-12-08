import 'dart:math' as math;

import 'package:flutter/animation.dart';
import 'package:flutter/widgets.dart';

import '../../foundation/lumen_theme.dart';

/// A compact loading indicator that respects reduced-motion preferences.
class LumenSpinner extends StatefulWidget {
  const LumenSpinner({
    this.size = 20,
    this.strokeWidth = 2.5,
    this.color,
    this.semanticLabel = 'Loading',
    super.key,
  })  : assert(size > 0),
        assert(strokeWidth > 0);

  final double size;
  final double strokeWidth;
  final Color? color;
  final String? semanticLabel;

  @override
  State<LumenSpinner> createState() => _LumenSpinnerState();
}

class _LumenSpinnerState extends State<LumenSpinner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncMotion();
  }

  void _syncMotion() {
    final reduceMotion = MediaQuery.disableAnimationsOf(context) ||
        LumenTheme.of(context).effectiveMotionDuration == Duration.zero;
    if (reduceMotion && _controller.isAnimating) {
      _controller.stop();
      _controller.value = 0.25;
    } else if (!reduceMotion && !_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? LumenTheme.of(context).colors.primary;
    return Semantics(
      label: widget.semanticLabel,
      liveRegion: false,
      child: ExcludeSemantics(
        child: SizedBox.square(
          dimension: widget.size,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) => CustomPaint(
              painter: _SpinnerPainter(
                progress: _controller.value,
                color: color,
                strokeWidth: widget.strokeWidth,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SpinnerPainter extends CustomPainter {
  const _SpinnerPainter({
    required this.progress,
    required this.color,
    required this.strokeWidth,
  });

  final double progress;
  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    final arcBounds = bounds.deflate(strokeWidth / 2);
    canvas.drawArc(
      arcBounds,
      -math.pi / 2 + progress * math.pi * 2,
      math.pi * 1.35,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(_SpinnerPainter oldDelegate) =>
      progress != oldDelegate.progress ||
      color != oldDelegate.color ||
      strokeWidth != oldDelegate.strokeWidth;
}

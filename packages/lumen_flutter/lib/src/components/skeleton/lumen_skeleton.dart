import 'package:flutter/widgets.dart';

import '../../foundation/lumen_theme.dart';

/// A neutral loading placeholder. Animation is opt-in.
class LumenSkeleton extends StatelessWidget {
  const LumenSkeleton({
    this.width,
    this.height = 16,
    this.radius,
    this.animate = false,
    super.key,
  });

  final double? width;
  final double height;
  final double? radius;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    final base = theme.colors.muted;
    final highlight = theme.colors.accent;
    final duration = animate ? theme.effectiveMotionDuration : Duration.zero;
    return TweenAnimationBuilder<Color?>(
      tween: ColorTween(begin: base, end: animate ? highlight : base),
      duration: duration,
      curve: theme.motion.standard,
      builder: (context, color, child) => Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(radius ?? theme.radius.sm),
        ),
      ),
    );
  }
}

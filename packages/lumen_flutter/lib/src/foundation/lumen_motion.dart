import 'package:flutter/animation.dart';

/// Motion durations and curves used by Lumen components.
class LumenMotion {
  const LumenMotion({
    this.instant = Duration.zero,
    this.fast = const Duration(milliseconds: 120),
    this.normal = const Duration(milliseconds: 180),
    this.slow = const Duration(milliseconds: 280),
    this.emphasized = const Cubic(0.2, 0, 0, 1),
    this.standard = Curves.easeInOut,
  });

  final Duration instant;
  final Duration fast;
  final Duration normal;
  final Duration slow;
  final Curve emphasized;
  final Curve standard;

  Duration resolve(Duration duration, {required bool reduceMotion}) {
    return reduceMotion ? Duration.zero : duration;
  }
}

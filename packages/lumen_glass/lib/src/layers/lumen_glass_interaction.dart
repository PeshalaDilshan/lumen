import 'package:flutter/widgets.dart';
import 'package:lumen_flutter/lumen_flutter.dart';

import '../engine/lumen_glass_engine_adapter.dart';

/// Adds a restrained, touch-responsive stretch to an interactive glass control.
///
/// This is opt-in: static glass surfaces do not pay for pointer tracking.
/// The effect automatically disables when Lumen or the platform requests
/// reduced motion.
class LumenGlassInteraction extends StatelessWidget {
  const LumenGlassInteraction({
    required this.child,
    this.enabled = true,
    this.interactionScale = 1.025,
    this.stretch = 0.16,
    this.resistance = 0.12,
    super.key,
  })  : assert(interactionScale > 0),
        assert(stretch >= 0),
        assert(resistance >= 0);

  /// Whether to enable pointer-driven glass movement.
  final bool enabled;

  /// Scale applied while the pointer is interacting with the control.
  final double interactionScale;

  /// Drag displacement multiplier. Set to zero to disable positional stretch.
  final double stretch;

  /// Non-linear drag resistance; higher values feel more restrained.
  final double resistance;

  /// Interactive child to animate.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = LumenTheme.maybeOf(context)?.reduceMotion ?? false;
    final platformDisablesAnimations =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;

    if (!enabled ||
        reduceMotion ||
        platformDisablesAnimations ||
        (interactionScale == 1 && stretch == 0)) {
      return child;
    }

    return LumenGlassEngineAdapter.buildInteraction(
      child: child,
      interactionScale: interactionScale,
      stretch: stretch,
      resistance: resistance,
    );
  }
}

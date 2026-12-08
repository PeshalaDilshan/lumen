import 'package:flutter/widgets.dart';

import '../../foundation/lumen_theme.dart';

/// A determinate linear progress indicator.
class LumenProgress extends StatelessWidget {
  const LumenProgress({
    required this.value,
    this.height = 8,
    this.semanticLabel,
    super.key,
  })  : assert(value >= 0 && value <= 1),
        assert(height > 0);

  /// Progress between 0.0 and 1.0.
  final double value;

  /// Height of the track in logical pixels.
  final double height;

  /// Accessible description announced with the current progress value.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);

    return Semantics(
      container: true,
      label: semanticLabel,
      value: '${(value * 100).round()}%',
      child: ExcludeSemantics(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(theme.radius.full),
          child: SizedBox(
            height: height,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ColoredBox(color: theme.colors.muted),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: AnimatedFractionallySizedBox(
                    duration: theme.effectiveMotionDuration,
                    curve: theme.motion.standard,
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: value,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: theme.colors.primary,
                        borderRadius: BorderRadius.circular(theme.radius.full),
                      ),
                      child: const SizedBox.expand(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

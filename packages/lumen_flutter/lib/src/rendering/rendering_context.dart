import 'package:flutter/widgets.dart';

/// Runtime information supplied to a surface renderer for one build.
class LumenRenderingContext {
  const LumenRenderingContext({
    required this.brightness,
    required this.textDirection,
    required this.devicePixelRatio,
    required this.reduceMotion,
    required this.highContrast,
    this.surfaceSize,
  });

  factory LumenRenderingContext.fromContext(
    BuildContext context, {
    Size? surfaceSize,
    Brightness? brightness,
    bool? reduceMotion,
  }) {
    final mediaQuery = MediaQuery.maybeOf(context);
    return LumenRenderingContext(
      brightness:
          brightness ?? mediaQuery?.platformBrightness ?? Brightness.light,
      textDirection: Directionality.maybeOf(context) ?? TextDirection.ltr,
      devicePixelRatio: View.of(context).devicePixelRatio,
      reduceMotion: reduceMotion ?? mediaQuery?.disableAnimations ?? false,
      highContrast: mediaQuery?.highContrast ?? false,
      surfaceSize: surfaceSize,
    );
  }

  final Brightness brightness;
  final TextDirection textDirection;
  final double devicePixelRatio;
  final bool reduceMotion;
  final bool highContrast;

  /// Measured size when both parent constraint axes are bounded.
  ///
  /// Unbounded surfaces receive null and should size themselves from layout.
  final Size? surfaceSize;

  bool get isDark => brightness == Brightness.dark;
}

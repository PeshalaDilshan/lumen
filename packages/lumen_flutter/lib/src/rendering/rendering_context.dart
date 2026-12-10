import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../foundation/lumen_color_scheme.dart';

/// Immutable environment information passed to a surface renderer.
@immutable
class LumenRenderingContext {
  const LumenRenderingContext({
    required this.buildContext,
    required this.colors,
    required this.isDark,
    required this.textDirection,
    required this.devicePixelRatio,
    required this.reduceMotion,
  });

  /// Flutter context for inherited platform and rendering information.
  final BuildContext buildContext;

  /// Semantic colors from the active Lumen theme.
  final LumenColorScheme colors;

  /// Whether the active Lumen theme is dark.
  final bool isDark;

  final TextDirection textDirection;

  /// Device pixel ratio reported by the current media environment.
  final double devicePixelRatio;

  /// Whether motion-sensitive effects should be reduced.
  final bool reduceMotion;
}

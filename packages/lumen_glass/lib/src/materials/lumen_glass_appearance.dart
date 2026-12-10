import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// Per-surface color and visibility configuration for Lumen Glass.
@immutable
final class LumenGlassAppearance {
  const LumenGlassAppearance({
    this.tint = const Color(0x00FFFFFF),
    this.visibility = 1,
  }) : assert(visibility >= 0 && visibility <= 1);

  /// Color mixed into the transmitted backdrop. Alpha controls tint strength.
  final Color tint;

  /// Materialization multiplier for the glass surface.
  final double visibility;
}

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// The two distinct optical variants supported by Lumen Glass.
enum LumenGlassVariant {
  /// Adaptive material for navigation, controls and floating interface chrome.
  regular,

  /// Permanently clearer material for carefully selected media-rich contexts.
  clear,
}

/// Per-surface appearance configuration for Lumen Glass.
@immutable
final class LumenGlassAppearance {
  const LumenGlassAppearance({
    this.variant = LumenGlassVariant.regular,
    this.brightness,
    this.tint = const Color(0x00FFFFFF),
    this.visibility = 1,
  }) : assert(visibility >= 0 && visibility <= 1);

  /// Selects the optical color model. A containing layer's settings take
  /// precedence so one shared layer never mixes Regular and Clear profiles.
  final LumenGlassVariant variant;

  /// Optional appearance override. When null, the Lumen theme brightness wins,
  /// followed by the platform brightness.
  final Brightness? brightness;

  /// Tint mixed with the transmitted backdrop. Alpha controls tint strength.
  final Color tint;

  /// Materialization multiplier for the glass surface.
  final double visibility;

  /// Creates a copy. Set [clearBrightness] to restore theme/platform resolution.
  LumenGlassAppearance copyWith({
    LumenGlassVariant? variant,
    Brightness? brightness,
    Color? tint,
    double? visibility,
    bool clearBrightness = false,
  }) {
    return LumenGlassAppearance(
      variant: variant ?? this.variant,
      brightness: clearBrightness ? null : brightness ?? this.brightness,
      tint: tint ?? this.tint,
      visibility: visibility ?? this.visibility,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LumenGlassAppearance &&
          variant == other.variant &&
          brightness == other.brightness &&
          tint == other.tint &&
          visibility == other.visibility;

  @override
  int get hashCode => Object.hash(variant, brightness, tint, visibility);
}

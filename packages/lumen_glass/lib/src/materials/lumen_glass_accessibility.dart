import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'lumen_glass_appearance.dart';
import 'lumen_glass_settings.dart';

/// Accessibility adjustments for Lumen Glass.
///
/// Flutter exposes high-contrast preferences through [MediaQuery], but does
/// not currently expose a cross-platform reduced-transparency preference.
/// Set [reduceTransparency] from the host application's accessibility
/// settings when that signal is available.
@immutable
final class LumenGlassAccessibility {
  const LumenGlassAccessibility({
    this.reduceTransparency = false,
    this.forceHighContrast = false,
  });

  /// Replaces Clear with a stronger, frosted Regular profile.
  final bool reduceTransparency;

  /// Applies high-contrast treatment even when the platform does not request it.
  final bool forceHighContrast;

  /// Resolves accessibility preferences into concrete renderer settings.
  LumenGlassSettings resolve(
    LumenGlassSettings settings, {
    required bool highContrast,
  }) {
    if (reduceTransparency) {
      return settings.copyWith(
        variant: LumenGlassVariant.regular,
        blurSigma: math.max(settings.blurSigma ?? 18, 18).toDouble(),
        tintAmount: math.max(settings.tintAmount ?? 0, 0.85).toDouble(),
        contourStrength: math
            .max(settings.contourStrength ?? 0, 0.9)
            .toDouble(),
        contourDirectionality: 1,
        bevelShadowStrength: math
            .max(settings.bevelShadowStrength ?? 0, 0.08)
            .toDouble(),
      );
    }

    if (highContrast || forceHighContrast) {
      return settings.copyWith(
        tintAmount: math.max(settings.tintAmount ?? 0, 0.45).toDouble(),
        contourStrength: math
            .max(settings.contourStrength ?? 0, 0.85)
            .toDouble(),
        contourDirectionality: 1,
      );
    }

    return settings;
  }
}

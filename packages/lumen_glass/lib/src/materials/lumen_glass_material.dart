import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:lumen_flutter/lumen_flutter.dart';

import 'lumen_glass_appearance.dart';

/// Typed material metadata consumed by the Lumen Glass renderer.
@immutable
final class LumenGlassMaterialData implements LumenMaterialExtensionData {
  const LumenGlassMaterialData({this.variant = LumenGlassVariant.regular});

  @override
  String get extensionId => 'lumen_glass';

  final LumenGlassVariant variant;
}

/// Reusable Lumen Glass material configuration and Apple-inspired presets.
///
/// Regular is the adaptive default. Clear is intended for media-rich content
/// and requires additional care for foreground contrast.
@immutable
final class LumenGlassMaterial {
  const LumenGlassMaterial({
    this.variant = LumenGlassVariant.regular,
    this.tint = const Color(0xFFF7F8FC),
    this.tintOpacity = 0.12,
    this.blurSigma,
    this.borderColor,
    this.borderOpacity = 0.18,
    this.borderRadius,
    this.shadows = const <BoxShadow>[],
    this.clipContent = true,
  })  : assert(tintOpacity >= 0 && tintOpacity <= 1),
        assert(blurSigma == null || blurSigma >= 0),
        assert(borderOpacity >= 0 && borderOpacity <= 1);

  /// Adaptive, general-purpose Apple-inspired glass for functional chrome.
  static const regular = LumenGlassMaterial();

  /// Clear glass for media-rich backgrounds and high-contrast foregrounds.
  static const clear = LumenGlassMaterial(
    variant: LumenGlassVariant.clear,
    tint: null,
    tintOpacity: 0,
  );

  /// More diffused Regular glass for prominent floating controls and menus.
  static const frosted = LumenGlassMaterial(
    tint: Color(0xFFFFFFFF),
    tintOpacity: 0.28,
    blurSigma: 18,
  );

  /// A selectively tinted Regular material for a primary action or emphasis.
  static const tinted = LumenGlassMaterial(
    tint: Color(0xFF5578E8),
    tintOpacity: 0.20,
  );

  /// A dark-tinted Regular material for deliberate brand treatments.
  static const dark = LumenGlassMaterial(
    tint: Color(0xFF20232B),
    tintOpacity: 0.28,
  );

  final LumenGlassVariant variant;
  final Color? tint;
  final double tintOpacity;
  final double? blurSigma;
  final Color? borderColor;
  final double borderOpacity;
  final BorderRadius? borderRadius;
  final List<BoxShadow> shadows;
  final bool clipContent;

  /// Converts this extension material into the renderer-neutral core contract.
  ///
  /// The typed [LumenGlassMaterialData] survives component-level
  /// [LumenMaterialDefinition.copyWith] calls without core knowing about glass.
  LumenMaterialDefinition toDefinition({
    BorderRadius? borderRadius,
  }) {
    return LumenMaterialDefinition(
      type: LumenMaterialType.glass,
      color: tint,
      opacity: tint == null ? 1 : tintOpacity,
      blurSigma: blurSigma,
      borderRadius: borderRadius ?? this.borderRadius,
      border: borderColor == null || borderOpacity == 0
          ? null
          : Border.all(color: borderColor!.withOpacity(borderOpacity)),
      shadows: shadows,
      clipContent: clipContent,
      extensionData: LumenGlassMaterialData(variant: variant),
    );
  }
}

import 'package:flutter/painting.dart';

/// Allows an optional rendering extension to attach typed, immutable
/// configuration to a core material without making core depend on that
/// extension.
///
/// The extension package owns the implementation. The core material pipeline
/// preserves this object when components resolve colors, borders or shadows.
abstract interface class LumenMaterialExtensionData {
  /// Stable identifier of the extension that understands this data.
  String get extensionId;
}

/// Describes the visual material requested by a Lumen component.
///
/// Core owns this neutral description. Optional rendering packages interpret
/// specialized material types without introducing dependencies into core.
enum LumenMaterialType {
  /// An ordinary opaque or translucent surface rendered by core.
  solid,

  /// A surface that allows background content to remain partially visible.
  ///
  /// Use an opacity below 1; [LumenSurface] also applies [blurSigma] when set.
  translucent,

  /// A surface intended for a specialized glass renderer.
  glass,
}

/// Immutable, renderer-agnostic material configuration.
class LumenMaterialDefinition {
  const LumenMaterialDefinition({
    this.type = LumenMaterialType.solid,
    this.color,
    this.opacity = 1,
    this.blurSigma,
    this.elevation = 0,
    this.borderRadius,
    this.border,
    this.shadows = const <BoxShadow>[],
    this.clipContent = true,
    this.extensionData,
  })  : assert(opacity >= 0 && opacity <= 1),
        assert(blurSigma == null || blurSigma >= 0),
        assert(elevation >= 0);

  final LumenMaterialType type;
  final Color? color;
  final double opacity;

  /// Backdrop blur amount. Null delegates to the active renderer's default;
  /// zero explicitly disables blur.
  final double? blurSigma;

  /// Theme elevation tier: 0 is flat, up to 1 uses level 1, up to 2 uses
  /// level 2, and larger values use level 3. Explicit [shadows] take priority.
  final double elevation;
  final BorderRadius? borderRadius;
  final Border? border;
  final List<BoxShadow> shadows;
  final bool clipContent;

  /// Optional configuration understood by a rendering extension.
  ///
  /// Core preserves this value but never interprets or imports its type.
  final LumenMaterialExtensionData? extensionData;

  /// Creates a copy while preserving unspecified values.
  ///
  /// Use the clear flags to remove nullable values and restore their defaults.
  LumenMaterialDefinition copyWith({
    LumenMaterialType? type,
    Color? color,
    double? opacity,
    double? blurSigma,
    double? elevation,
    BorderRadius? borderRadius,
    Border? border,
    List<BoxShadow>? shadows,
    bool? clipContent,
    LumenMaterialExtensionData? extensionData,
    bool clearColor = false,
    bool clearBlurSigma = false,
    bool clearBorderRadius = false,
    bool clearBorder = false,
    bool clearExtensionData = false,
  }) {
    return LumenMaterialDefinition(
      type: type ?? this.type,
      color: clearColor ? null : color ?? this.color,
      opacity: opacity ?? this.opacity,
      blurSigma: clearBlurSigma ? null : blurSigma ?? this.blurSigma,
      elevation: elevation ?? this.elevation,
      borderRadius: clearBorderRadius
          ? null
          : borderRadius ?? this.borderRadius,
      border: clearBorder ? null : border ?? this.border,
      shadows: shadows ?? this.shadows,
      clipContent: clipContent ?? this.clipContent,
      extensionData: clearExtensionData
          ? null
          : extensionData ?? this.extensionData,
    );
  }
}

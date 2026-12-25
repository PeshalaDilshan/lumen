import 'package:flutter/painting.dart';

import '../materials/lumen_material_definition.dart';
import '../rendering/surface_renderer.dart';
import 'lumen_breakpoints.dart';
import 'lumen_color_scheme.dart';
import 'lumen_motion.dart';
import 'lumen_radius.dart';
import 'lumen_shadows.dart';
import 'lumen_spacing.dart';
import 'lumen_typography.dart';

/// Built-in visual identities. Style is independent of brightness.
enum LumenStyle { lumen, slate, mist, ember, sage, mono, aurora }

/// Brightness used by a Lumen theme.
enum LumenBrightness { light, dark }

/// Immutable configuration for the Lumen design system.
class LumenThemeData {
  const LumenThemeData({
    required this.style,
    required this.brightness,
    required this.colors,
    required this.typography,
    this.spacing = const LumenSpacing(),
    this.radius = const LumenRadius(),
    this.shadows = const LumenShadows(),
    this.motion = const LumenMotion(),
    this.breakpoints = const LumenBreakpoints(),
    this.motionDuration = const Duration(milliseconds: 180),
    this.reduceMotion = false,
    this.surfaceRenderer,
    this.surfaceMaterial,
  });

  final LumenStyle style;
  final LumenBrightness brightness;
  final LumenColorScheme colors;
  final LumenTypography typography;
  final LumenSpacing spacing;
  final LumenRadius radius;
  final LumenShadows shadows;
  final LumenMotion motion;
  final LumenBreakpoints breakpoints;
  final Duration motionDuration;
  final bool reduceMotion;

  /// Optional renderer supplied by an extension such as lumen_glass.
  ///
  /// Core remains fully functional when this is null.
  final LumenSurfaceRenderer? surfaceRenderer;

  /// Optional default material applied by Lumen components that expose a
  /// surface. Extensions can use this to enable a consistent visual treatment
  /// across cards, buttons, navigation surfaces, and overlays.
  final LumenMaterialDefinition? surfaceMaterial;

  bool get isDark => brightness == LumenBrightness.dark;

  Duration get effectiveMotionDuration =>
      motion.resolve(motionDuration, reduceMotion: reduceMotion);

  factory LumenThemeData.light({
    LumenStyle style = LumenStyle.lumen,
    LumenColorScheme? colors,
    LumenBreakpoints breakpoints = const LumenBreakpoints(),
    LumenSurfaceRenderer? surfaceRenderer,
    LumenMaterialDefinition? surfaceMaterial,
  }) {
    return LumenThemeData.fromStyle(
      style: style,
      brightness: LumenBrightness.light,
      colors: colors,
      breakpoints: breakpoints,
      surfaceRenderer: surfaceRenderer,
      surfaceMaterial: surfaceMaterial,
    );
  }

  factory LumenThemeData.dark({
    LumenStyle style = LumenStyle.lumen,
    LumenColorScheme? colors,
    LumenBreakpoints breakpoints = const LumenBreakpoints(),
    LumenSurfaceRenderer? surfaceRenderer,
    LumenMaterialDefinition? surfaceMaterial,
  }) {
    return LumenThemeData.fromStyle(
      style: style,
      brightness: LumenBrightness.dark,
      colors: colors,
      breakpoints: breakpoints,
      surfaceRenderer: surfaceRenderer,
      surfaceMaterial: surfaceMaterial,
    );
  }

  factory LumenThemeData.fromStyle({
    required LumenStyle style,
    required LumenBrightness brightness,
    LumenColorScheme? colors,
    LumenSpacing spacing = const LumenSpacing(),
    LumenRadius radius = const LumenRadius(),
    LumenShadows shadows = const LumenShadows(),
    LumenMotion motion = const LumenMotion(),
    LumenBreakpoints breakpoints = const LumenBreakpoints(),
    Duration motionDuration = const Duration(milliseconds: 180),
    bool reduceMotion = false,
    LumenSurfaceRenderer? surfaceRenderer,
    LumenMaterialDefinition? surfaceMaterial,
  }) {
    final base = brightness == LumenBrightness.dark
        ? LumenColorScheme.dark
        : LumenColorScheme.light;
    final palette = colors ?? _paletteFor(style, base, brightness);
    return LumenThemeData(
      style: style,
      brightness: brightness,
      colors: palette,
      typography: LumenTypography.defaults(color: palette.foreground),
      spacing: spacing,
      radius: radius,
      shadows: shadows,
      motion: motion,
      breakpoints: breakpoints,
      motionDuration: motionDuration,
      reduceMotion: reduceMotion,
      surfaceRenderer: surfaceRenderer,
      surfaceMaterial: surfaceMaterial,
    );
  }

  /// Creates a theme copy. Set a clear flag to remove optional surface config.
  LumenThemeData copyWith({
    LumenStyle? style,
    LumenBrightness? brightness,
    LumenColorScheme? colors,
    LumenTypography? typography,
    LumenSpacing? spacing,
    LumenRadius? radius,
    LumenShadows? shadows,
    LumenMotion? motion,
    LumenBreakpoints? breakpoints,
    Duration? motionDuration,
    bool? reduceMotion,
    LumenSurfaceRenderer? surfaceRenderer,
    LumenMaterialDefinition? surfaceMaterial,
    bool clearSurfaceRenderer = false,
    bool clearSurfaceMaterial = false,
  }) {
    return LumenThemeData(
      style: style ?? this.style,
      brightness: brightness ?? this.brightness,
      colors: colors ?? this.colors,
      typography: typography ?? this.typography,
      spacing: spacing ?? this.spacing,
      radius: radius ?? this.radius,
      shadows: shadows ?? this.shadows,
      motion: motion ?? this.motion,
      breakpoints: breakpoints ?? this.breakpoints,
      motionDuration: motionDuration ?? this.motionDuration,
      reduceMotion: reduceMotion ?? this.reduceMotion,
      surfaceRenderer:
          clearSurfaceRenderer ? null : surfaceRenderer ?? this.surfaceRenderer,
      surfaceMaterial:
          clearSurfaceMaterial ? null : surfaceMaterial ?? this.surfaceMaterial,
    );
  }

  static Color _contrastingForeground(Color background) {
    const lightForeground = Color(0xFFFFFFFF);
    const darkForeground = Color(0xFF111827);
    final backgroundLuminance = background.computeLuminance();
    final lightContrast = (1.0 + 0.05) / (backgroundLuminance + 0.05);
    final darkLuminance = darkForeground.computeLuminance();
    final darkContrast = (backgroundLuminance + 0.05) / (darkLuminance + 0.05);
    return lightContrast >= darkContrast ? lightForeground : darkForeground;
  }

  static LumenColorScheme _paletteFor(
    LumenStyle style,
    LumenColorScheme base,
    LumenBrightness brightness,
  ) {
    final primary = switch ((style, brightness)) {
      (LumenStyle.lumen, LumenBrightness.light) => const Color(0xFF5B5BD6),
      (LumenStyle.slate, LumenBrightness.light) => const Color(0xFF475569),
      (LumenStyle.mist, LumenBrightness.light) => const Color(0xFF64748B),
      (LumenStyle.ember, LumenBrightness.light) => const Color(0xFFC2410C),
      (LumenStyle.sage, LumenBrightness.light) => const Color(0xFF4D7C5A),
      (LumenStyle.mono, LumenBrightness.light) => const Color(0xFF27272A),
      (LumenStyle.aurora, LumenBrightness.light) => const Color(0xFF0F766E),
      (LumenStyle.lumen, LumenBrightness.dark) => const Color(0xFF818CF8),
      (LumenStyle.slate, LumenBrightness.dark) => const Color(0xFF94A3B8),
      (LumenStyle.mist, LumenBrightness.dark) => const Color(0xFFCBD5E1),
      (LumenStyle.ember, LumenBrightness.dark) => const Color(0xFFFB923C),
      (LumenStyle.sage, LumenBrightness.dark) => const Color(0xFF86A98C),
      (LumenStyle.mono, LumenBrightness.dark) => const Color(0xFFE4E4E7),
      (LumenStyle.aurora, LumenBrightness.dark) => const Color(0xFF2DD4BF),
    };
    final primaryForeground = _contrastingForeground(primary);

    return base.copyWith(
      primary: primary,
      primaryForeground: primaryForeground,
      focus: primary,
    );
  }
}

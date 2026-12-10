import 'package:flutter/painting.dart';

import 'lumen_breakpoints.dart';
import 'lumen_color_scheme.dart';
import 'lumen_motion.dart';
import 'lumen_radius.dart';
import 'lumen_shadows.dart';
import 'lumen_spacing.dart';
import 'lumen_typography.dart';
import '../rendering/surface_renderer.dart';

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

  /// Optional renderer used by renderer-aware Lumen surfaces.
  ///
  /// When null, core components use the lightweight default renderer.
  final LumenSurfaceRenderer? surfaceRenderer;

  bool get isDark => brightness == LumenBrightness.dark;

  Duration get effectiveMotionDuration =>
      motion.resolve(motionDuration, reduceMotion: reduceMotion);

  factory LumenThemeData.light({
    LumenStyle style = LumenStyle.lumen,
    LumenColorScheme? colors,
    LumenSurfaceRenderer? surfaceRenderer,
  }) {
    return LumenThemeData.fromStyle(
      style: style,
      brightness: LumenBrightness.light,
      colors: colors,
      surfaceRenderer: surfaceRenderer,
    );
  }

  factory LumenThemeData.dark({
    LumenStyle style = LumenStyle.lumen,
    LumenColorScheme? colors,
    LumenSurfaceRenderer? surfaceRenderer,
  }) {
    return LumenThemeData.fromStyle(
      style: style,
      brightness: LumenBrightness.dark,
      colors: colors,
      surfaceRenderer: surfaceRenderer,
    );
  }

  factory LumenThemeData.fromStyle({
    required LumenStyle style,
    required LumenBrightness brightness,
    LumenColorScheme? colors,
    LumenSurfaceRenderer? surfaceRenderer,
    LumenSpacing spacing = const LumenSpacing(),
    LumenRadius radius = const LumenRadius(),
    LumenShadows shadows = const LumenShadows(),
    LumenMotion motion = const LumenMotion(),
    LumenBreakpoints breakpoints = const LumenBreakpoints(),
    bool reduceMotion = false,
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
      reduceMotion: reduceMotion,
      surfaceRenderer: surfaceRenderer,
    );
  }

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
      surfaceRenderer: surfaceRenderer ?? this.surfaceRenderer,
    );
  }

  static LumenColorScheme _paletteFor(
    LumenStyle style,
    LumenColorScheme base,
    LumenBrightness brightness,
  ) {
    final primary = switch (style) {
      LumenStyle.lumen => const Color(0xFF5B5BD6),
      LumenStyle.slate => const Color(0xFF475569),
      LumenStyle.mist => const Color(0xFF64748B),
      LumenStyle.ember => const Color(0xFFEA580C),
      LumenStyle.sage => const Color(0xFF4D7C5A),
      LumenStyle.mono => const Color(0xFF27272A),
      LumenStyle.aurora => const Color(0xFF0D9488),
    };
    final primaryForeground = style == LumenStyle.mono &&
            brightness == LumenBrightness.light
        ? const Color(0xFFFFFFFF)
        : base.primaryForeground;
    return base.copyWith(
      primary: primary,
      primaryForeground: primaryForeground,
      focus: primary,
    );
  }
}

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// Semantic colors used by Lumen components.
@immutable
class LumenColorScheme {
  const LumenColorScheme({
    required this.background,
    required this.foreground,
    required this.surface,
    required this.surfaceForeground,
    required this.primary,
    required this.primaryForeground,
    required this.secondary,
    required this.secondaryForeground,
    required this.muted,
    required this.mutedForeground,
    required this.accent,
    required this.accentForeground,
    required this.destructive,
    required this.destructiveForeground,
    required this.border,
    required this.input,
    required this.focus,
  });

  final Color background;
  final Color foreground;
  final Color surface;
  final Color surfaceForeground;
  final Color primary;
  final Color primaryForeground;
  final Color secondary;
  final Color secondaryForeground;
  final Color muted;
  final Color mutedForeground;
  final Color accent;
  final Color accentForeground;
  final Color destructive;
  final Color destructiveForeground;
  final Color border;
  final Color input;
  final Color focus;

  static const light = LumenColorScheme(
    background: Color(0xFFFFFFFF),
    foreground: Color(0xFF171717),
    surface: Color(0xFFFFFFFF),
    surfaceForeground: Color(0xFF171717),
    primary: Color(0xFF5B5BD6),
    primaryForeground: Color(0xFFFFFFFF),
    secondary: Color(0xFFF2F2F5),
    secondaryForeground: Color(0xFF27272A),
    muted: Color(0xFFF4F4F5),
    mutedForeground: Color(0xFF6F6F78),
    accent: Color(0xFFF4F4F5),
    accentForeground: Color(0xFF27272A),
    destructive: Color(0xFFDC2626),
    destructiveForeground: Color(0xFFFFFFFF),
    border: Color(0xFFE4E4E7),
    input: Color(0xFF8A8A93),
    focus: Color(0xFF6366F1),
  );

  static const dark = LumenColorScheme(
    background: Color(0xFF09090B),
    foreground: Color(0xFFFAFAFA),
    surface: Color(0xFF18181B),
    surfaceForeground: Color(0xFFFAFAFA),
    primary: Color(0xFF818CF8),
    primaryForeground: Color(0xFF11112B),
    secondary: Color(0xFF27272A),
    secondaryForeground: Color(0xFFFAFAFA),
    muted: Color(0xFF27272A),
    mutedForeground: Color(0xFFA1A1AA),
    accent: Color(0xFF27272A),
    accentForeground: Color(0xFFFAFAFA),
    destructive: Color(0xFFF87171),
    destructiveForeground: Color(0xFF450A0A),
    border: Color(0xFF3F3F46),
    input: Color(0xFF71717A),
    focus: Color(0xFFA5B4FC),
  );

  /// Creates a copy with selected semantic colors replaced.
  LumenColorScheme copyWith({
    Color? background,
    Color? foreground,
    Color? surface,
    Color? surfaceForeground,
    Color? primary,
    Color? primaryForeground,
    Color? secondary,
    Color? secondaryForeground,
    Color? muted,
    Color? mutedForeground,
    Color? accent,
    Color? accentForeground,
    Color? destructive,
    Color? destructiveForeground,
    Color? border,
    Color? input,
    Color? focus,
  }) {
    return LumenColorScheme(
      background: background ?? this.background,
      foreground: foreground ?? this.foreground,
      surface: surface ?? this.surface,
      surfaceForeground: surfaceForeground ?? this.surfaceForeground,
      primary: primary ?? this.primary,
      primaryForeground: primaryForeground ?? this.primaryForeground,
      secondary: secondary ?? this.secondary,
      secondaryForeground: secondaryForeground ?? this.secondaryForeground,
      muted: muted ?? this.muted,
      mutedForeground: mutedForeground ?? this.mutedForeground,
      accent: accent ?? this.accent,
      accentForeground: accentForeground ?? this.accentForeground,
      destructive: destructive ?? this.destructive,
      destructiveForeground:
          destructiveForeground ?? this.destructiveForeground,
      border: border ?? this.border,
      input: input ?? this.input,
      focus: focus ?? this.focus,
    );
  }
}

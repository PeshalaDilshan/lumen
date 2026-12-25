import 'package:flutter/painting.dart';

/// Text styles exposed by the Lumen design system.
class LumenTypography {
  const LumenTypography({
    required this.display,
    required this.headline,
    required this.title,
    required this.body,
    required this.label,
  });

  final TextStyle display;
  final TextStyle headline;
  final TextStyle title;
  final TextStyle body;
  final TextStyle label;

  /// A compact secondary text style derived from [label].
  ///
  /// This keeps compact supporting text consistent for custom typography
  /// while avoiding a second disconnected type scale.
  TextStyle get caption => label.copyWith(fontSize: 12, height: 1.3);

  factory LumenTypography.defaults({required Color color}) {
    return LumenTypography(
      display: TextStyle(
        color: color,
        fontSize: 40,
        height: 1.1,
        fontWeight: FontWeight.w700,
        letterSpacing: -1.5,
      ),
      headline: TextStyle(
        color: color,
        fontSize: 28,
        height: 1.2,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.7,
      ),
      title: TextStyle(
        color: color,
        fontSize: 20,
        height: 1.3,
        fontWeight: FontWeight.w600,
      ),
      body: TextStyle(
        color: color,
        fontSize: 14,
        height: 1.5,
        fontWeight: FontWeight.w400,
      ),
      label: TextStyle(
        color: color,
        fontSize: 13,
        height: 1.3,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}

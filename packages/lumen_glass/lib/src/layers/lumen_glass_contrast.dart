import 'package:flutter/widgets.dart';
import 'package:lumen_flutter/lumen_flutter.dart';

/// Gives foreground content a solid, contrast-safe backing over glass.
///
/// The backing uses the active Lumen surface color at full opacity. Inherited
/// text and icon colors are selected to meet WCAG AA's 4.5:1 contrast target
/// against that backing. Child widgets that set their own explicit colors
/// remain responsible for their own contrast.
class LumenGlassContrast extends StatelessWidget {
  const LumenGlassContrast({
    required this.child,
    this.padding = EdgeInsets.zero,
    this.borderRadius = BorderRadius.zero,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final BorderRadiusGeometry borderRadius;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    final background = theme.colors.surface.withValues(alpha: 1);
    final preferredForeground =
        theme.colors.surfaceForeground.withValues(alpha: 1);
    final foreground = _contrastRatio(preferredForeground, background) >= 4.5
        ? preferredForeground
        : _bestBlackOrWhite(background);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: borderRadius,
      ),
      child: Padding(
        padding: padding,
        child: DefaultTextStyle.merge(
          style: theme.typography.body.copyWith(color: foreground),
          child: IconTheme.merge(
            data: IconThemeData(color: foreground),
            child: child,
          ),
        ),
      ),
    );
  }
}

Color _bestBlackOrWhite(Color background) {
  const black = Color(0xFF000000);
  const white = Color(0xFFFFFFFF);
  return _contrastRatio(black, background) >=
          _contrastRatio(white, background)
      ? black
      : white;
}

double _contrastRatio(Color foreground, Color background) {
  final foregroundLuminance = foreground.computeLuminance();
  final backgroundLuminance = background.computeLuminance();
  final lighter = foregroundLuminance > backgroundLuminance
      ? foregroundLuminance
      : backgroundLuminance;
  final darker = foregroundLuminance > backgroundLuminance
      ? backgroundLuminance
      : foregroundLuminance;
  return (lighter + 0.05) / (darker + 0.05);
}

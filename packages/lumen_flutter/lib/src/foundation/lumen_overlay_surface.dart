import 'package:flutter/widgets.dart';

import 'lumen_theme.dart';

/// Shared visual surface for floating and modal Lumen overlays.
class LumenOverlaySurface extends StatelessWidget {
  const LumenOverlaySurface({
    required this.child,
    this.padding = EdgeInsets.zero,
    this.width,
    this.maxWidth,
    this.maxHeight,
    this.borderRadius,
    this.elevation = 2,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double? width;
  final double? maxWidth;
  final double? maxHeight;
  final BorderRadiusGeometry? borderRadius;
  final int elevation;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    final radius = borderRadius ?? BorderRadius.circular(theme.radius.lg);
    final shadows = switch (elevation) {
      0 => const <BoxShadow>[],
      1 => theme.shadows.level1,
      2 => theme.shadows.level2,
      _ => theme.shadows.level3,
    };

    return Container(
      width: width,
      padding: padding,
      constraints: BoxConstraints(
        maxWidth: maxWidth ?? double.infinity,
        maxHeight: maxHeight ?? double.infinity,
      ),
      decoration: BoxDecoration(
        color: theme.colors.surface,
        border: Border.all(color: theme.colors.border),
        borderRadius: radius,
        boxShadow: shadows,
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}

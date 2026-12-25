import 'package:flutter/widgets.dart';

/// A centered content container with an application-controlled maximum width.
///
/// The container uses incoming constraints and never assumes a device or
/// viewport size. [padding] remains inside the maximum width so content keeps
/// a consistent reading inset at both compact and expanded sizes.
class LumenResponsiveContainer extends StatelessWidget {
  const LumenResponsiveContainer({
    required this.child,
    this.maxWidth = 1200,
    this.padding = EdgeInsets.zero,
    this.alignment = Alignment.center,
    super.key,
  }) : assert(maxWidth > 0);

  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry padding;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// A themed name for Flutter's constraint-driven aspect-ratio primitive.
class LumenAspectRatio extends StatelessWidget {
  const LumenAspectRatio({
    required this.aspectRatio,
    required this.child,
    super.key,
  }) : assert(aspectRatio > 0);

  final double aspectRatio;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(aspectRatio: aspectRatio, child: child);
  }
}

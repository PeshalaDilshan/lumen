import 'package:flutter/widgets.dart';

/// A non-interactive dimming veil for Clear glass over bright media.
///
/// Place this as a sibling above the media and below the glass controls in a
/// [Stack]. The default 35% black veil follows Apple's Liquid Glass guidance
/// for bright backgrounds; adjust it for the actual content and contrast.
class LumenGlassDimming extends StatelessWidget {
  const LumenGlassDimming({
    this.opacity = 0.35,
    this.color = const Color(0xFF000000),
    super.key,
  }) : assert(opacity >= 0 && opacity <= 1);

  /// Opacity of the dimming color, from fully transparent to opaque.
  final double opacity;

  /// Color used for the dimming veil.
  final Color color;

  @override
  Widget build(BuildContext context) {
    if (opacity == 0) return const SizedBox.expand();

    return IgnorePointer(
      child: ExcludeSemantics(
        child: ColoredBox(
          color: color.withValues(alpha: opacity),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

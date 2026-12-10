import 'package:flutter/widgets.dart';
import 'package:liquid_glass_renderer/liquid_glass_renderer.dart' as liquid;

/// Shared rendering layer for sibling Lumen glass surfaces.
class LumenGlassLayer extends StatelessWidget {
  const LumenGlassLayer({
    required this.child,
    this.settings = const liquid.LiquidGlassSettings(),
    this.appearance,
    this.fake = false,
    this.useBackdropGroup = false,
    super.key,
  });

  final Widget child;
  final liquid.LiquidGlassSettings settings;
  final liquid.LiquidGlassAppearance? appearance;
  final bool fake;
  final bool useBackdropGroup;

  @override
  Widget build(BuildContext context) => liquid.LiquidGlassLayer(
        settings: settings,
        defaultAppearance: appearance,
        fake: fake,
        useBackdropGroup: useBackdropGroup,
        child: child,
      );
}

/// Merges nearby glass silhouettes into one continuous surface.
class LumenGlassBlendGroup extends StatelessWidget {
  const LumenGlassBlendGroup({
    required this.child,
    this.blend = 20,
    super.key,
  }) : assert(blend >= 0);

  final Widget child;
  final double blend;

  @override
  Widget build(BuildContext context) =>
      liquid.LiquidGlassBlendGroup(blend: blend, child: child);
}

/// Bounded backdrop capture for nested glass-on-glass compositions.
class LumenGlassCapture extends StatelessWidget {
  const LumenGlassCapture({
    required this.child,
    this.bleed,
    super.key,
  });

  final Widget child;
  final EdgeInsets? bleed;

  @override
  Widget build(BuildContext context) =>
      liquid.LiquidGlassCapture(bleed: bleed, child: child);
}

/// Animates glass materialization while retaining the subtree's layout.
class LumenGlassVisibility extends StatelessWidget {
  const LumenGlassVisibility({
    required this.visible,
    required this.child,
    this.duration = const Duration(milliseconds: 220),
    super.key,
  });

  final bool visible;
  final Widget child;
  final Duration duration;

  @override
  Widget build(BuildContext context) => liquid.LiquidGlassVisibility(
        visible: visible,
        duration: duration,
        child: child,
      );
}

/// Preloads shaders and GPU resources before the first glass surface mounts.
Future<void> precacheLumenGlass() => liquid.LiquidGlass.precache();

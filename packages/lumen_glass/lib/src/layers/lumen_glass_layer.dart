import 'package:flutter/widgets.dart';
import 'package:lumen_flutter/lumen_flutter.dart';

import '../engine/lumen_glass_engine_adapter.dart';
import '../materials/lumen_glass_accessibility.dart';
import '../materials/lumen_glass_appearance.dart';
import '../materials/lumen_glass_settings.dart';
import 'lumen_glass_render_scope.dart';

/// Shared rendering scope for sibling Lumen Glass surfaces.
///
/// A layer must use one optical variant. Put Regular and Clear surfaces in
/// separate layers; sibling shapes then share one backdrop capture and profile.
class LumenGlassLayer extends StatelessWidget {
  const LumenGlassLayer({
    required this.child,
    this.settings = const LumenGlassSettings(),
    this.appearance,
    this.accessibility = const LumenGlassAccessibility(),
    this.forceFallback = false,
    this.useBackdropGroup = false,
    super.key,
  });

  final Widget child;
  final LumenGlassSettings settings;
  final LumenGlassAppearance? appearance;
  final LumenGlassAccessibility accessibility;

  /// Forces the lightweight fallback renderer, useful for previews and tests.
  final bool forceFallback;

  /// Shares backdrop capture work between compatible glass layers.
  final bool useBackdropGroup;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.maybeOf(context);
    final brightness = appearance?.brightness ??
        (theme == null
            ? MediaQuery.maybeOf(context)?.platformBrightness ??
                Brightness.light
            : theme.isDark
                ? Brightness.dark
                : Brightness.light);
    final highContrast = MediaQuery.maybeOf(context)?.highContrast ?? false;
    final resolvedSettings = accessibility.resolve(
      settings,
      highContrast: highContrast,
    );
    final resolvedAppearance = (appearance ??
            LumenGlassAppearance(variant: resolvedSettings.variant))
        .copyWith(
      variant: resolvedSettings.variant,
      brightness: brightness,
    );

    return LumenGlassRenderScope(
      settings: resolvedSettings,
      requestedVariant: settings.variant,
      brightness: brightness,
      child: LumenGlassEngineAdapter.buildLayer(
        settings: resolvedSettings,
        appearance: resolvedAppearance,
        brightness: brightness,
        forceFallback: forceFallback,
        useBackdropGroup: useBackdropGroup,
        child: child,
      ),
    );
  }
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
      LumenGlassEngineAdapter.buildBlendGroup(
        blend: blend,
        child: child,
      );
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
      LumenGlassEngineAdapter.buildCapture(
        bleed: bleed,
        child: child,
      );
}

/// Controls materialization of a glass subtree while retaining its layout.
class LumenGlassVisibility extends StatelessWidget {
  const LumenGlassVisibility({
    required this.visibility,
    required this.child,
    super.key,
  }) : assert(visibility >= 0 && visibility <= 1);

  final double visibility;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      LumenGlassEngineAdapter.buildVisibility(
        visibility: visibility,
        child: child,
      );
}

/// Preloads shader programs and GPU resources before the first glass surface.
Future<void> precacheLumenGlass() => LumenGlassEngineAdapter.precache();

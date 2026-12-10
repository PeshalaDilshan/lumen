import 'package:flutter/widgets.dart';

import '../foundation/lumen_theme.dart';
import '../foundation/lumen_theme_data.dart';
import 'material_definition.dart';
import 'rendering_context.dart';
import 'surface_renderer.dart';

/// A renderer-aware surface shared by Lumen components.
///
/// Components should compose this primitive instead of implementing their own
/// glass or blur variants. The active renderer is supplied by [LumenThemeData]
/// and defaults to [LumenDefaultSurfaceRenderer].
class LumenSurface extends StatelessWidget {
  const LumenSurface({
    required this.child,
    this.material = const LumenMaterialDefinition(),
    this.borderRadius,
    this.clipBehavior = Clip.antiAlias,
    super.key,
  });

  final Widget child;
  final LumenMaterialDefinition material;
  final BorderRadiusGeometry? borderRadius;
  final Clip clipBehavior;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.maybeOf(context);
    final themeData = theme ?? LumenThemeData.light();
    final renderer =
        themeData.surfaceRenderer ?? const LumenDefaultSurfaceRenderer();
    final media = MediaQuery.maybeOf(context);

    return renderer.buildSurface(
      context: LumenRenderingContext(
        buildContext: context,
        colors: themeData.colors,
        isDark: themeData.isDark,
        textDirection: Directionality.maybeOf(context) ?? TextDirection.ltr,
        devicePixelRatio: media?.devicePixelRatio ?? 1,
        reduceMotion:
            themeData.reduceMotion || (media?.disableAnimations ?? false),
      ),
      material: material,
      child: child,
      borderRadius: borderRadius,
      clipBehavior: clipBehavior,
    );
  }
}

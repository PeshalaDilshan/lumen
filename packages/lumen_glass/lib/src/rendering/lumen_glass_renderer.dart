import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter/widgets.dart';
import 'package:lumen_flutter/lumen_flutter.dart';

import '../engine/lumen_glass_engine.dart';

/// Initial Liquid Glass renderer for Lumen surfaces.
///
/// This first implementation provides backdrop blur and a translucent tint.
/// Refraction, environment lighting, custom shaders, and advanced
/// compositing will be introduced by subsequent engine milestones.
class LumenGlassRenderer extends LumenSurfaceRenderer {
  const LumenGlassRenderer({
    this.engine = const LumenGlassEngine(),
  });

  final LumenGlassEngine engine;

  @override
  String get id => 'lumen.glass';

  @override
  LumenRenderingCapabilities get capabilities =>
      const LumenRenderingCapabilities(backdropFilter: true);

  @override
  Widget buildSurface({
    required LumenRenderingContext context,
    required LumenMaterialDefinition material,
    required Widget child,
    BorderRadiusGeometry? borderRadius,
    Clip clipBehavior = Clip.antiAlias,
  }) {
    final tint = (material.color ?? context.colors.surface)
        .withOpacity(material.opacity);

    Widget content = DecoratedBox(
      decoration: BoxDecoration(
        color: tint,
        borderRadius: borderRadius,
        border: material.borderColor == null || material.borderWidth == 0
            ? null
            : Border.all(
                color: material.borderColor!,
                width: material.borderWidth,
              ),
      ),
      child: child,
    );

    final blurSigma = engine.resolveBlurSigma(material.blurSigma);
    if (blurSigma > 0) {
      content = BackdropFilter(
        filter: ui.ImageFilter.blur(
          sigmaX: blurSigma,
          sigmaY: blurSigma,
        ),
        child: content,
      );
    }

    if (borderRadius != null) {
      return ClipRRect(
        borderRadius: borderRadius,
        clipBehavior: clipBehavior,
        child: content,
      );
    }

    if (clipBehavior != Clip.none) {
      return ClipRect(clipBehavior: clipBehavior, child: content);
    }

    return content;
  }
}

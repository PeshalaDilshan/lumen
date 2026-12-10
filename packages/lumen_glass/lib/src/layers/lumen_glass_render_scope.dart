import 'package:flutter/widgets.dart';

import '../materials/lumen_glass_settings.dart';

/// Resolved Lumen Glass configuration shared by shapes in one rendering layer.
class LumenGlassRenderScope extends InheritedWidget {
  const LumenGlassRenderScope({
    required this.settings,
    required this.brightness,
    required super.child,
    super.key,
  });

  final LumenGlassSettings settings;
  final Brightness brightness;

  static LumenGlassRenderScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LumenGlassRenderScope>();

  @override
  bool updateShouldNotify(LumenGlassRenderScope oldWidget) =>
      settings != oldWidget.settings || brightness != oldWidget.brightness;
}

import 'package:flutter/widgets.dart';

import '../../foundation/lumen_control_focus.dart';
import '../../foundation/lumen_theme.dart';
import '../../materials/lumen_material_definition.dart';
import '../../rendering/lumen_surface.dart';

/// A themed content surface with optional interaction.
class LumenCard extends StatefulWidget {
  const LumenCard({
    required this.child,
    this.padding,
    this.onTap,
    this.showBorder = true,
    this.elevation = LumenCardElevation.none,
    this.material,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final bool showBorder;
  final LumenCardElevation elevation;

  /// Optional rendering material. Supply a glass material while using an
  /// extension renderer to give this existing card a glass appearance.
  final LumenMaterialDefinition? material;

  @override
  State<LumenCard> createState() => _LumenCardState();
}

enum LumenCardElevation { none, low, medium }

class _LumenCardState extends State<LumenCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    final shadows = switch (widget.elevation) {
      LumenCardElevation.none => const <BoxShadow>[],
      LumenCardElevation.low => theme.shadows.level1,
      LumenCardElevation.medium => theme.shadows.level2,
    };
    final interactive = widget.onTap != null;
    final activeShadows = _hovered && interactive &&
            widget.elevation == LumenCardElevation.none
        ? theme.shadows.level1
        : shadows;
    final material = widget.material ?? theme.surfaceMaterial;
    final background = _hovered && interactive
        ? theme.colors.accent
        : theme.colors.surface;

    Widget surface = AnimatedContainer(
      duration: theme.effectiveMotionDuration,
      curve: theme.motion.standard,
      constraints: BoxConstraints(minHeight: interactive ? 44 : 0),
      padding: widget.padding ?? EdgeInsets.all(theme.spacing.lg),
      decoration: material == null
          ? BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(theme.radius.lg),
              border: widget.showBorder
                  ? Border.all(color: theme.colors.border)
                  : null,
              boxShadow: activeShadows,
            )
          : const BoxDecoration(),
      child: widget.child,
    );

    if (material != null) {
      surface = LumenSurface(
        material: material.copyWith(
          color: material.color ?? background,
          borderRadius: material.borderRadius ??
              BorderRadius.circular(theme.radius.lg),
          border: widget.showBorder
              ? material.border ?? Border.all(color: theme.colors.border)
              : const Border.fromBorderSide(BorderSide.none),
          shadows: material.shadows.isEmpty
              ? activeShadows
              : material.shadows,
        ),
        child: surface,
      );
    }

    return Semantics(
      button: interactive,
      enabled: interactive,
      child: LumenControlFocus(
        enabled: interactive,
        onActivate: widget.onTap,
        borderRadius: theme.radius.lg,
        child: MouseRegion(
          cursor: interactive
              ? SystemMouseCursors.click
              : SystemMouseCursors.basic,
          onEnter: (_) {
            if (interactive) setState(() => _hovered = true);
          },
          onExit: (_) {
            if (_hovered) setState(() => _hovered = false);
          },
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onTap,
            child: surface,
          ),
        ),
      ),
    );
  }
}

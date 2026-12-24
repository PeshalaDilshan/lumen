import 'package:flutter/widgets.dart';

import '../../foundation/lumen_control_focus.dart';
import '../../foundation/lumen_theme.dart';
import '../../foundation/lumen_theme_data.dart';
import '../../materials/lumen_material_definition.dart';
import '../../rendering/lumen_surface.dart';

/// A themed content surface with optional interaction.
class LumenCard extends StatelessWidget {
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
  Widget build(BuildContext context) {
    if (onTap == null) {
      // Static cards do not need focus, hover, pointer or gesture machinery.
      return _buildSurface(LumenTheme.of(context), hovered: false);
    }
    return _InteractiveLumenCard(card: this);
  }

  Widget _buildSurface(LumenThemeData theme, {required bool hovered}) {
    final interactive = onTap != null;
    final shadows = switch (elevation) {
      LumenCardElevation.none => const <BoxShadow>[],
      LumenCardElevation.low => theme.shadows.level1,
      LumenCardElevation.medium => theme.shadows.level2,
    };
    final activeShadows =
        hovered && interactive && elevation == LumenCardElevation.none
        ? theme.shadows.level1
        : shadows;
    final effectiveMaterial = material ?? theme.surfaceMaterial;
    final background = hovered && interactive
        ? theme.colors.accent
        : theme.colors.surface;

    Widget surface = AnimatedContainer(
      duration: theme.effectiveMotionDuration,
      curve: theme.motion.standard,
      constraints: interactive
          ? const BoxConstraints(minHeight: 44)
          : const BoxConstraints(),
      padding: padding ?? EdgeInsets.all(theme.spacing.lg),
      decoration: effectiveMaterial == null
          ? BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(theme.radius.lg),
              border: showBorder
                  ? Border.all(color: theme.colors.border)
                  : null,
              boxShadow: activeShadows,
            )
          : const BoxDecoration(),
      child: child,
    );

    if (effectiveMaterial != null) {
      surface = LumenSurface(
        material: effectiveMaterial.copyWith(
          color: effectiveMaterial.color ?? background,
          borderRadius:
              effectiveMaterial.borderRadius ??
              BorderRadius.circular(theme.radius.lg),
          border: showBorder
              ? effectiveMaterial.border ??
                    Border.all(color: theme.colors.border)
              : const Border.fromBorderSide(BorderSide.none),
          shadows: effectiveMaterial.shadows.isEmpty
              ? activeShadows
              : effectiveMaterial.shadows,
        ),
        child: surface,
      );
    }

    return surface;
  }
}

enum LumenCardElevation { none, low, medium }

class _InteractiveLumenCard extends StatefulWidget {
  const _InteractiveLumenCard({required this.card});

  final LumenCard card;

  @override
  State<_InteractiveLumenCard> createState() => _InteractiveLumenCardState();
}

class _InteractiveLumenCardState extends State<_InteractiveLumenCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final card = widget.card;
    final theme = LumenTheme.of(context);

    return Semantics(
      button: true,
      enabled: true,
      child: LumenControlFocus(
        enabled: true,
        onActivate: card.onTap,
        borderRadius: theme.radius.lg,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) {
            if (!_hovered) setState(() => _hovered = true);
          },
          onExit: (_) {
            if (_hovered) setState(() => _hovered = false);
          },
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: card.onTap,
            child: card._buildSurface(theme, hovered: _hovered),
          ),
        ),
      ),
    );
  }
}

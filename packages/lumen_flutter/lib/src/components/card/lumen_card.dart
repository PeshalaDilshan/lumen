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

/// Lays out a card's primary content alongside an optional trailing action.
class LumenCardHeader extends StatelessWidget {
  const LumenCardHeader({
    required this.child,
    this.action,
    this.padding,
    super.key,
  });

  final Widget child;
  final Widget? action;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    return Padding(
      padding: padding ?? EdgeInsets.all(theme.spacing.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: child),
          if (action != null) ...[
            SizedBox(width: theme.spacing.md),
            Align(
              alignment: AlignmentDirectional.topEnd,
              child: action!,
            ),
          ],
        ],
      ),
    );
  }
}

/// Applies the shared title typography and foreground color for card headings.
class LumenCardTitle extends StatelessWidget {
  const LumenCardTitle({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    return DefaultTextStyle(
      style: theme.typography.title.copyWith(
        color: theme.colors.foreground,
        fontWeight: FontWeight.w600,
      ),
      child: child,
    );
  }
}

/// Applies the muted text style for card descriptions.
class LumenCardDescription extends StatelessWidget {
  const LumenCardDescription({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    return DefaultTextStyle(
      style: theme.typography.body.copyWith(color: theme.colors.mutedForeground),
      child: child,
    );
  }
}

/// Adds the standard horizontal inset to a card's main content.
class LumenCardContent extends StatelessWidget {
  const LumenCardContent({
    required this.child,
    this.padding,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    return Padding(
      padding:
          padding ?? EdgeInsets.symmetric(horizontal: theme.spacing.lg),
      child: DefaultTextStyle(
        style: theme.typography.body.copyWith(color: theme.colors.foreground),
        child: child,
      ),
    );
  }
}

/// Places card actions in a responsive footer row.
class LumenCardFooter extends StatelessWidget {
  const LumenCardFooter({
    required this.actions,
    this.padding,
    super.key,
  });

  final List<Widget> actions;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    return Container(
      padding:
          padding ??
          EdgeInsets.fromLTRB(
            theme.spacing.lg,
            theme.spacing.md,
            theme.spacing.lg,
            theme.spacing.lg,
          ),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: theme.colors.border)),
      ),
      child: Wrap(
        alignment: WrapAlignment.end,
        spacing: theme.spacing.sm,
        runSpacing: theme.spacing.sm,
        children: actions,
      ),
    );
  }
}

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

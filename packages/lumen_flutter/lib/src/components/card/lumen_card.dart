import 'package:flutter/widgets.dart';

import '../../foundation/lumen_control_focus.dart';
import '../../foundation/lumen_theme.dart';

/// A themed content surface with optional interaction.
class LumenCard extends StatefulWidget {
  const LumenCard({
    required this.child,
    this.padding,
    this.onTap,
    this.showBorder = true,
    this.elevation = LumenCardElevation.none,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final bool showBorder;
  final LumenCardElevation elevation;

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
            child: AnimatedContainer(
              duration: theme.effectiveMotionDuration,
              curve: theme.motion.standard,
              constraints: BoxConstraints(minHeight: interactive ? 44 : 0),
              padding: widget.padding ?? EdgeInsets.all(theme.spacing.lg),
              decoration: BoxDecoration(
                color: _hovered && interactive
                    ? theme.colors.accent
                    : theme.colors.surface,
                borderRadius: BorderRadius.circular(theme.radius.lg),
                border: widget.showBorder
                    ? Border.all(color: theme.colors.border)
                    : null,
                boxShadow: activeShadows,
              ),
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}

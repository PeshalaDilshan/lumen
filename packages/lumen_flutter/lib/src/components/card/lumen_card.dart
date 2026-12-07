import 'package:flutter/widgets.dart';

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
    return MouseRegion(
      cursor: widget.onTap == null
          ? SystemMouseCursors.basic
          : SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: theme.effectiveMotionDuration,
          curve: Curves.easeOut,
          padding: widget.padding ?? EdgeInsets.all(theme.spacing.lg),
          decoration: BoxDecoration(
            color: _hovered && widget.onTap != null
                ? theme.colors.accent
                : theme.colors.surface,
            borderRadius: BorderRadius.circular(theme.radius.lg),
            border: widget.showBorder
                ? Border.all(color: theme.colors.border)
                : null,
            boxShadow: shadows,
          ),
          child: widget.child,
        ),
      ),
    );
  }
}

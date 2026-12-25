import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../foundation/lumen_theme.dart';

/// A keyboard-focusable row used by Lumen selection menus.
class LumenMenuItem extends StatefulWidget {
  const LumenMenuItem({
    required this.child,
    required this.index,
    this.onPressed,
    this.enabled = true,
    this.autofocus = true,
    super.key,
  });

  final Widget child;
  final int index;
  final VoidCallback? onPressed;
  final bool enabled;
  final bool autofocus;

  @override
  State<LumenMenuItem> createState() => _LumenMenuItemState();
}

class _LumenMenuItemState extends State<LumenMenuItem> {
  bool _hovered = false;
  bool _focused = false;

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (!widget.enabled || event is! KeyDownEvent) {
      return KeyEventResult.ignored;
    }

    if (event.logicalKey == LogicalKeyboardKey.enter ||
        event.logicalKey == LogicalKeyboardKey.space) {
      widget.onPressed?.call();
      return KeyEventResult.handled;
    }

    if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
      FocusScope.of(context).nextFocus();
      return KeyEventResult.handled;
    }

    if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
      FocusScope.of(context).previousFocus();
      return KeyEventResult.handled;
    }

    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    final highlighted = _hovered || _focused;

    return FocusTraversalOrder(
      order: NumericFocusOrder(widget.index.toDouble()),
      child: Focus(
        autofocus: widget.autofocus && widget.enabled,
        canRequestFocus: widget.enabled,
        skipTraversal: !widget.enabled,
        onFocusChange: (focused) => setState(() => _focused = focused),
        onKeyEvent: _handleKeyEvent,
        child: MouseRegion(
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: Semantics(
            button: true,
            enabled: widget.enabled,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: widget.enabled ? widget.onPressed : null,
              child: Container(
                constraints: const BoxConstraints(minHeight: 44),
                padding: EdgeInsets.symmetric(
                  horizontal: theme.spacing.sm,
                  vertical: theme.spacing.xs,
                ),
                decoration: BoxDecoration(
                  color: highlighted
                      ? theme.colors.accent
                      : const Color(0x00000000),
                  borderRadius: BorderRadius.circular(theme.radius.sm),
                ),
                child: widget.child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

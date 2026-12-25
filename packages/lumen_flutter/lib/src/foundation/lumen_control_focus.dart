import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'lumen_theme.dart';

/// Adds consistent keyboard activation and a visible focus indicator to controls.
class LumenControlFocus extends StatefulWidget {
  const LumenControlFocus({
    required this.enabled,
    required this.onActivate,
    required this.child,
    this.borderRadius = 6,
    this.onKeyEvent,
    this.focusNode,
    super.key,
  });

  final bool enabled;
  final VoidCallback? onActivate;
  final Widget child;
  final double borderRadius;
  final KeyEventResult Function(FocusNode node, KeyEvent event)? onKeyEvent;
  final FocusNode? focusNode;

  @override
  State<LumenControlFocus> createState() => _LumenControlFocusState();
}

class _LumenControlFocusState extends State<LumenControlFocus> {
  bool _showFocus = false;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    return Focus(
      // This ancestor observes key events from the actual control focus node.
      // It must not become a second keyboard-traversal target.
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: widget.onKeyEvent,
      child: FocusableActionDetector(
        focusNode: widget.focusNode,
        enabled: widget.enabled,
        onShowFocusHighlight: (value) {
          if (_showFocus != value) setState(() => _showFocus = value);
        },
        shortcuts: const <ShortcutActivator, Intent>{
          SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
          SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
        },
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (intent) {
              if (widget.enabled) widget.onActivate?.call();
              return null;
            },
          ),
        },
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(
              color: _showFocus ? theme.colors.focus : const Color(0x00000000),
              width: 1.5,
            ),
            borderRadius: BorderRadius.circular(widget.borderRadius),
          ),
          child: widget.child,
        ),
      ),
    );
  }
}

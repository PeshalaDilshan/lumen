import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Keeps keyboard traversal within a focusable subtree.
class LumenFocusTrap extends StatefulWidget {
  const LumenFocusTrap({
    required this.child,
    this.autofocus = true,
    this.onEscape,
    super.key,
  });

  final Widget child;
  final bool autofocus;
  final VoidCallback? onEscape;

  @override
  State<LumenFocusTrap> createState() => _LumenFocusTrapState();
}

class _LumenFocusTrapState extends State<LumenFocusTrap> {
  late final FocusScopeNode _scopeNode =
      FocusScopeNode(debugLabel: 'Lumen focus trap');

  @override
  void dispose() {
    _scopeNode.dispose();
    super.dispose();
  }

  KeyEventResult _handleKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    if (event.logicalKey == LogicalKeyboardKey.escape &&
        widget.onEscape != null) {
      widget.onEscape!();
      return KeyEventResult.handled;
    }
    if (event.logicalKey != LogicalKeyboardKey.tab) {
      return KeyEventResult.ignored;
    }
    final moved = HardwareKeyboard.instance.isShiftPressed
        ? _scopeNode.previousFocus()
        : _scopeNode.nextFocus();
    if (!moved) {
      _scopeNode.requestFocus();
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    return FocusScope(
      node: _scopeNode,
      autofocus: widget.autofocus,
      onKeyEvent: _handleKey,
      child: FocusTraversalGroup(child: widget.child),
    );
  }
}

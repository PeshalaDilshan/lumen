import 'package:flutter/widgets.dart';

import '../../foundation/lumen_theme.dart';

/// Shared anchored overlay used by Lumen selection controls.
class LumenMenuAnchor extends StatefulWidget {
  const LumenMenuAnchor({
    required this.builder,
    required this.menuBuilder,
    this.width,
    super.key,
  });

  final Widget Function(BuildContext context, bool isOpen, VoidCallback toggle)
      builder;
  final Widget Function(BuildContext context, VoidCallback close) menuBuilder;
  final double? width;

  @override
  State<LumenMenuAnchor> createState() => _LumenMenuAnchorState();
}

class _LumenMenuAnchorState extends State<LumenMenuAnchor> {
  final OverlayPortalController _controller = OverlayPortalController();
  final LayerLink _layerLink = LayerLink();
  final FocusNode _triggerFocusNode = FocusNode(debugLabel: 'Lumen menu trigger');
  final FocusScopeNode _menuFocusScopeNode =
      FocusScopeNode(debugLabel: 'Lumen menu');
  bool _isOpen = false;

  void _toggle() {
    if (_isOpen) {
      _close();
    } else {
      _controller.show();
      setState(() => _isOpen = true);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _isOpen) _menuFocusScopeNode.requestFocus();
      });
    }
  }

  void _close({bool restoreFocus = true}) {
    if (!_isOpen) return;
    _controller.hide();
    setState(() => _isOpen = false);
    if (restoreFocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _triggerFocusNode.requestFocus();
      });
    }
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;

    if (_isOpen && event.logicalKey == LogicalKeyboardKey.escape) {
      _close();
      return KeyEventResult.handled;
    }

    if (!_isOpen &&
        (event.logicalKey == LogicalKeyboardKey.arrowDown ||
            event.logicalKey == LogicalKeyboardKey.enter ||
            event.logicalKey == LogicalKeyboardKey.space)) {
      _toggle();
      return KeyEventResult.handled;
    }

    return KeyEventResult.ignored;
  }

  @override
  void dispose() {
    _triggerFocusNode.dispose();
    _menuFocusScopeNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    return Focus(
      onKeyEvent: _handleKeyEvent,
      child: OverlayPortal(
        controller: _controller,
        overlayChildBuilder: (context) => Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _close(restoreFocus: false),
                child: const SizedBox.expand(),
              ),
            ),
            CompositedTransformFollower(
              link: _layerLink,
              showWhenUnlinked: false,
              targetAnchor: Alignment.bottomLeft,
              followerAnchor: Alignment.topLeft,
              offset: const Offset(0, 4),
              child: FocusScope(
                node: _menuFocusScopeNode,
                child: FocusTraversalGroup(
                  policy: OrderedTraversalPolicy(),
                  child: Container(
                    width: widget.width ?? 240,
                    constraints: const BoxConstraints(maxHeight: 280),
                    decoration: BoxDecoration(
                      color: theme.colors.surface,
                      border: Border.all(color: theme.colors.border),
                      borderRadius: BorderRadius.circular(theme.radius.md),
                      boxShadow: theme.shadows.level2,
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: widget.menuBuilder(
                      context,
                      () => _close(),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        child: CompositedTransformTarget(
          link: _layerLink,
          child: Semantics(
            button: true,
            expanded: _isOpen,
            child: Focus(
              focusNode: _triggerFocusNode,
              child: widget.builder(context, _isOpen, _toggle),
            ),
          ),
        ),
      ),
    );
  }
}

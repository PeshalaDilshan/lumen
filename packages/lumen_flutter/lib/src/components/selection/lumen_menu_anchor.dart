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
  final GlobalKey _targetKey = GlobalKey();
  final FocusNode _triggerFocusNode = FocusNode(debugLabel: 'Lumen menu trigger');
  final FocusScopeNode _menuFocusScopeNode =
      FocusScopeNode(debugLabel: 'Lumen menu');
  bool _isOpen = false;
  bool _alignRight = false;
  bool _openAbove = false;
  double _menuWidth = 240;

  void _toggle() {
    if (_isOpen) {
      _close();
    } else {
      _controller.show();
      setState(() => _isOpen = true);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_isOpen) return;
        _measurePlacement();
        _menuFocusScopeNode.requestFocus();
      });
    }
  }

  void _measurePlacement() {
    final renderObject = _targetKey.currentContext?.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.hasSize) return;

    final media = MediaQuery.of(context);
    final targetOrigin = renderObject.localToGlobal(Offset.zero);
    final targetSize = renderObject.size;
    final safeRight = media.size.width - media.padding.right - 8;
    final safeBottom = media.size.height - media.padding.bottom;
    final safeTop = media.padding.top;
    final maxWidth = (media.size.width - media.padding.horizontal - 16)
        .clamp(0.0, double.infinity)
        .toDouble();
    final desiredWidth = widget.width ?? targetSize.width;
    final nextWidth = desiredWidth.clamp(0.0, maxWidth).toDouble();
    final nextAlignRight = targetOrigin.dx + nextWidth > safeRight;
    final spaceBelow =
        safeBottom - (targetOrigin.dy + targetSize.height);
    final spaceAbove = targetOrigin.dy - safeTop;
    final nextOpenAbove = spaceBelow < 280 && spaceAbove > spaceBelow;

    if (_menuWidth == nextWidth &&
        _alignRight == nextAlignRight &&
        _openAbove == nextOpenAbove) {
      return;
    }

    setState(() {
      _menuWidth = nextWidth;
      _alignRight = nextAlignRight;
      _openAbove = nextOpenAbove;
    });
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
              targetAnchor: Alignment(
                _alignRight ? 1 : -1,
                _openAbove ? -1 : 1,
              ),
              followerAnchor: Alignment(
                _alignRight ? 1 : -1,
                _openAbove ? 1 : -1,
              ),
              offset: Offset(0, _openAbove ? -4 : 4),
              child: FocusScope(
                node: _menuFocusScopeNode,
                child: FocusTraversalGroup(
                  policy: OrderedTraversalPolicy(),
                  child: Container(
                    width: _menuWidth,
                    constraints: const BoxConstraints(maxHeight: 280),
                    decoration: BoxDecoration(
                      color: theme.colors.surface,
                      border: Border.all(color: theme.colors.border),
                      borderRadius: BorderRadius.circular(theme.radius.md),
                      boxShadow: theme.shadows.level2,
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: widget.menuBuilder(context, () => _close()),
                  ),
                ),
              ),
            ),
          ],
        ),
        child: CompositedTransformTarget(
          key: _targetKey,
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

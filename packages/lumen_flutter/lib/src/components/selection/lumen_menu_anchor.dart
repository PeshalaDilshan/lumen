import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../foundation/lumen_overlay_surface.dart';
import '../../foundation/lumen_theme.dart';

/// Shared anchored overlay used by Lumen selection controls.
class LumenMenuAnchor extends StatefulWidget {
  const LumenMenuAnchor({
    required this.builder,
    required this.menuBuilder,
    this.width,
    this.enabled = true,
    this.semanticLabel,
    super.key,
  });

  final Widget Function(BuildContext context, bool isOpen, VoidCallback toggle)
      builder;
  final Widget Function(BuildContext context, VoidCallback close) menuBuilder;
  final double? width;
  final bool enabled;
  final String? semanticLabel;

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
  bool _isTriggerFocused = false;
  bool _alignRight = false;
  bool _openAbove = false;
  double _menuWidth = 240;
  double _menuMaxHeight = 280;

  void _schedulePlacement() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _isOpen) _measurePlacement();
    });
  }

  void _toggle() {
    if (!widget.enabled && !_isOpen) return;
    if (_isOpen) {
      _close();
    } else {
      _controller.show();
      setState(() => _isOpen = true);
      _schedulePlacement();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_isOpen) return;
        _menuFocusScopeNode.requestFocus();
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isOpen) _schedulePlacement();
  }

  void _measurePlacement() {
    final renderObject = _targetKey.currentContext?.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.hasSize) return;

    final media = MediaQuery.of(context);
    final targetOrigin = renderObject.localToGlobal(Offset.zero);
    final targetSize = renderObject.size;
    final safeRight = media.size.width - media.padding.right - 8;
    final safeBottom = media.size.height -
        (media.viewInsets.bottom > media.padding.bottom
            ? media.viewInsets.bottom
            : media.padding.bottom);
    final safeTop = media.padding.top;
    final maxWidth = (media.size.width - media.padding.horizontal - 16)
        .clamp(1.0, double.infinity)
        .toDouble();
    final desiredWidth = widget.width ?? targetSize.width;
    final nextWidth = desiredWidth.clamp(1.0, maxWidth).toDouble();
    final nextAlignRight = targetOrigin.dx + nextWidth > safeRight;
    final spaceBelow =
        (safeBottom - (targetOrigin.dy + targetSize.height)).clamp(0.0, double.infinity);
    final spaceAbove =
        (targetOrigin.dy - safeTop).clamp(0.0, double.infinity);
    final nextOpenAbove = spaceBelow < 280 && spaceAbove > spaceBelow;
    final availableHeight = nextOpenAbove ? spaceAbove : spaceBelow;
    final nextMaxHeight = (availableHeight - 8).clamp(1.0, 280.0).toDouble();

    if (_menuWidth == nextWidth &&
        _alignRight == nextAlignRight &&
        _openAbove == nextOpenAbove &&
        _menuMaxHeight == nextMaxHeight) {
      return;
    }

    setState(() {
      _menuWidth = nextWidth;
      _alignRight = nextAlignRight;
      _openAbove = nextOpenAbove;
      _menuMaxHeight = nextMaxHeight;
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

    if (widget.enabled &&
        !_isOpen &&
        (event.logicalKey == LogicalKeyboardKey.arrowDown ||
            event.logicalKey == LogicalKeyboardKey.enter ||
            event.logicalKey == LogicalKeyboardKey.space)) {
      _toggle();
      return KeyEventResult.handled;
    }

    return KeyEventResult.ignored;
  }

  @override
  void didUpdateWidget(covariant LumenMenuAnchor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.enabled && !widget.enabled && _isOpen) {
      _controller.hide();
      _isOpen = false;
      _menuFocusScopeNode.unfocus();
    }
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
      canRequestFocus: false,
      skipTraversal: true,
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
                  child: LumenOverlaySurface(
                    width: _menuWidth,
                    maxHeight: _menuMaxHeight,
                    borderRadius: BorderRadius.circular(theme.radius.md),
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
            container: widget.semanticLabel != null,
            button: true,
            enabled: widget.enabled,
            expanded: _isOpen,
            label: widget.semanticLabel,
            focusable: widget.enabled,
            focused: _isTriggerFocused,
            onTap: widget.semanticLabel != null && widget.enabled
                ? _toggle
                : null,
            child: ExcludeSemantics(
              excluding: widget.semanticLabel != null,
              child: final trigger = Focus(
                    canRequestFocus: widget.enabled,
                    focusNode: _triggerFocusNode,
                    onFocusChange: (focused) {
                      if (_isTriggerFocused != focused) {
                        setState(() => _isTriggerFocused = focused);
                      }
                    },
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: _isTriggerFocused
                              ? theme.colors.focus
                              : const Color(0x00000000),
                          width: 2,
                        ),
                        borderRadius: BorderRadius.circular(theme.radius.md),
                      ),
                      child: widget.builder(context, _isOpen, _toggle),
                    ),
                  );,
            ),
          ),
        ),
      ),
    );
  }
}

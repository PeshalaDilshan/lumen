import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../foundation/lumen_overlay_surface.dart';
import '../../foundation/lumen_theme.dart';

/// A lightweight anchored panel opened by its trigger.
class LumenPopover extends StatefulWidget {
  const LumenPopover({
    required this.trigger,
    required this.content,
    this.width = 260,
    this.alignment = Alignment.topLeft,
    this.offset = const Offset(0, 6),
    super.key,
  }) : assert(width > 0);

  final Widget trigger;
  final Widget content;
  final double width;
  final Alignment alignment;
  final Offset offset;

  @override
  State<LumenPopover> createState() => _LumenPopoverState();
}

class _LumenPopoverState extends State<LumenPopover> {
  final OverlayPortalController _portal = OverlayPortalController();
  final LayerLink _link = LayerLink();
  final GlobalKey _targetKey = GlobalKey();
  final FocusNode _triggerFocus = FocusNode(debugLabel: 'Lumen popover trigger');
  bool _open = false;
  bool _alignRight = false;
  bool _openAbove = false;
  late double _surfaceWidth = widget.width;
  double _surfaceMaxHeight = 280;

  void _schedulePlacement() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _open) _measurePlacement();
    });
  }

  void _measurePlacement() {
    final renderObject = _targetKey.currentContext?.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.hasSize) return;

    final media = MediaQuery.of(context);
    final targetOrigin = renderObject.localToGlobal(Offset.zero);
    final targetSize = renderObject.size;
    final safeLeft = media.padding.left + 8;
    final safeRight = media.size.width - media.padding.right - 8;
    final safeTop = media.padding.top + 8;
    final safeBottom = media.size.height -
        (media.viewInsets.bottom > media.padding.bottom
            ? media.viewInsets.bottom
            : media.padding.bottom) -
        8;
    final maxWidth = (safeRight - safeLeft)
        .clamp(1.0, double.infinity)
        .toDouble();
    final nextWidth = widget.width.clamp(1.0, maxWidth).toDouble();
    final nextAlignRight = targetOrigin.dx + nextWidth > safeRight;
    final spaceBelow = (safeBottom -
            (targetOrigin.dy + targetSize.height + widget.offset.dy))
        .clamp(0.0, double.infinity)
        .toDouble();
    final spaceAbove =
        (targetOrigin.dy - safeTop - widget.offset.dy)
            .clamp(0.0, double.infinity)
            .toDouble();
    final nextOpenAbove = spaceBelow < 280 && spaceAbove > spaceBelow;
    final availableHeight = nextOpenAbove ? spaceAbove : spaceBelow;
    final nextMaxHeight =
        (availableHeight * 0.7).clamp(1.0, 420.0).toDouble();

    if (_surfaceWidth == nextWidth &&
        _alignRight == nextAlignRight &&
        _openAbove == nextOpenAbove &&
        _surfaceMaxHeight == nextMaxHeight) {
      return;
    }

    setState(() {
      _surfaceWidth = nextWidth;
      _alignRight = nextAlignRight;
      _openAbove = nextOpenAbove;
      _surfaceMaxHeight = nextMaxHeight;
    });
  }

  void _toggle() {
    if (_open) {
      _close();
    } else {
      _portal.show();
      setState(() => _open = true);
      _schedulePlacement();
    }
  }

  void _close({bool restoreFocus = true}) {
    if (!_open) return;
    _portal.hide();
    setState(() => _open = false);
    if (restoreFocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _triggerFocus.requestFocus();
      });
    }
  }

  KeyEventResult _handleKey(FocusNode node, KeyEvent event) {
    if (event is KeyDownEvent &&
        _open &&
        event.logicalKey == LogicalKeyboardKey.escape) {
      _close();
      return KeyEventResult.handled;
    }
    if (event is KeyDownEvent &&
        !_open &&
        (event.logicalKey == LogicalKeyboardKey.enter ||
            event.logicalKey == LogicalKeyboardKey.space ||
            event.logicalKey == LogicalKeyboardKey.arrowDown)) {
      _toggle();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  void didUpdateWidget(covariant LumenPopover oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.width != widget.width && _open) _schedulePlacement();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_open) _schedulePlacement();
  }

  @override
  void dispose() {
    _triggerFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    final targetAnchor = Alignment(
      _alignRight ? 1 : -1,
      _openAbove ? -1 : 1,
    );
    final followerAnchor = _openAbove
        ? (_alignRight ? Alignment.bottomRight : Alignment.bottomLeft)
        : (_alignRight ? Alignment.topRight : widget.alignment);
    final followerOffset = Offset(
      widget.offset.dx,
      _openAbove ? -widget.offset.dy : widget.offset.dy,
    );

    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: _handleKey,
      child: OverlayPortal(
        controller: _portal,
        overlayChildBuilder: (context) => Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: () => _close(restoreFocus: false),
                child: const SizedBox.expand(),
              ),
            ),
            CompositedTransformFollower(
              link: _link,
              showWhenUnlinked: false,
              targetAnchor: targetAnchor,
              followerAnchor: followerAnchor,
              offset: followerOffset,
              child: LumenOverlaySurface(
                width: _surfaceWidth,
                maxWidth: MediaQuery.sizeOf(context).width - 16,
                maxHeight: _surfaceMaxHeight,
                padding: EdgeInsets.all(theme.spacing.sm),
                child: widget.content,
              ),
            ),
          ],
        ),
        child: CompositedTransformTarget(
          key: _targetKey,
          link: _link,
          child: Semantics(
            button: true,
            expanded: _open,
            child: Focus(
              focusNode: _triggerFocus,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _toggle,
                child: widget.trigger,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

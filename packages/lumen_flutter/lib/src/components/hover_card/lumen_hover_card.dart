import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../foundation/lumen_overlay_surface.dart';
import '../../foundation/lumen_theme.dart';

/// A rich preview shown while its trigger is hovered or keyboard-focused.
///
/// Unlike [LumenTooltip], the preview can contain interactive content. The
/// pointer can move from the trigger into the preview without dismissing it.
class LumenHoverCard extends StatefulWidget {
  const LumenHoverCard({
    required this.trigger,
    required this.content,
    this.width = 320,
    this.openDelay = const Duration(milliseconds: 350),
    this.closeDelay = const Duration(milliseconds: 180),
    this.offset = const Offset(0, 8),
    this.preferBelow = true,
    super.key,
  }) : assert(width > 0),
       assert(openDelay >= Duration.zero),
       assert(closeDelay >= Duration.zero);

  final Widget trigger;
  final Widget content;
  final double width;
  final Duration openDelay;
  final Duration closeDelay;
  final Offset offset;
  final bool preferBelow;

  @override
  State<LumenHoverCard> createState() => _LumenHoverCardState();
}

class _LumenHoverCardState extends State<LumenHoverCard> {
  final OverlayPortalController _portal = OverlayPortalController();
  final LayerLink _link = LayerLink();
  final GlobalKey _targetKey = GlobalKey();
  final FocusNode _focusNode = FocusNode(debugLabel: 'Lumen hover card');
  Timer? _openTimer;
  Timer? _closeTimer;
  bool _visible = false;
  bool _triggerHovered = false;
  bool _contentHovered = false;
  bool _focused = false;
  bool _contentFocused = false;
  bool _alignRight = false;
  bool _openAbove = false;
  double _surfaceWidth = 320;
  double _surfaceMaxHeight = 280;

  bool get _shouldRemainOpen =>
      _triggerHovered || _contentHovered || _focused || _contentFocused;

  void _schedulePlacement() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _visible) _measurePlacement();
    });
  }

  void _measurePlacement() {
    final object = _targetKey.currentContext?.findRenderObject();
    if (object is! RenderBox || !object.hasSize) return;
    final media = MediaQuery.of(context);
    final origin = object.localToGlobal(Offset.zero);
    final size = object.size;
    final top = media.padding.top + 8;
    final bottom = media.size.height -
        (media.viewInsets.bottom > media.padding.bottom
            ? media.viewInsets.bottom
            : media.padding.bottom) -
        8;
    final maxWidth =
        (media.size.width - media.padding.horizontal - 16)
            .clamp(1.0, double.infinity)
            .toDouble();
    final width = widget.width.clamp(1.0, maxWidth).toDouble();
    final alignRight = origin.dx + width > media.size.width - media.padding.right - 8;
    final below = (bottom - origin.dy - size.height - widget.offset.dy)
        .clamp(0.0, double.infinity)
        .toDouble();
    final above = (origin.dy - top - widget.offset.dy)
        .clamp(0.0, double.infinity)
        .toDouble();
    final openAbove = widget.preferBelow
        ? below < 180 && above > below
        : above < 180 && below > above;
    final maxHeight =
        (openAbove ? above : below).clamp(1.0, 360.0).toDouble();
    if (_surfaceWidth == width &&
        _openAbove == openAbove &&
        _alignRight == alignRight &&
        _surfaceMaxHeight == maxHeight) {
      return;
    }
    setState(() {
      _surfaceWidth = width;
      _openAbove = openAbove;
      _alignRight = alignRight;
      _surfaceMaxHeight = maxHeight;
    });
  }

  void _scheduleOpen() {
    _closeTimer?.cancel();
    if (_visible || _openTimer?.isActive == true) return;
    _openTimer = Timer(widget.openDelay, () {
      if (!mounted || !_shouldRemainOpen || _visible) return;
      _portal.show();
      setState(() => _visible = true);
      _schedulePlacement();
    });
  }

  void _scheduleClose() {
    _openTimer?.cancel();
    _closeTimer?.cancel();
    _closeTimer = Timer(widget.closeDelay, () {
      if (!mounted || _shouldRemainOpen || !_visible) return;
      _portal.hide();
      setState(() => _visible = false);
    });
  }

  void _onTriggerHover(bool value) {
    _triggerHovered = value;
    value ? _scheduleOpen() : _scheduleClose();
  }

  void _onContentHover(bool value) {
    _contentHovered = value;
    value ? _scheduleOpen() : _scheduleClose();
  }

  void _onFocus(bool value) {
    _focused = value;
    value ? _scheduleOpen() : _scheduleClose();
  }

  void _onContentFocus(bool value) {
    _contentFocused = value;
    value ? _scheduleOpen() : _scheduleClose();
  }

  KeyEventResult _handleKey(FocusNode node, KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.escape &&
        _visible) {
      _triggerHovered = false;
      _contentHovered = false;
      _focused = false;
      _contentFocused = false;
      _openTimer?.cancel();
      _closeTimer?.cancel();
      _portal.hide();
      setState(() => _visible = false);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _focusNode.requestFocus();
      });
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  void didUpdateWidget(covariant LumenHoverCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.width != widget.width ||
        oldWidget.offset != widget.offset ||
        oldWidget.preferBelow != widget.preferBelow) {
      _schedulePlacement();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_visible) _schedulePlacement();
  }

  @override
  void dispose() {
    _openTimer?.cancel();
    _closeTimer?.cancel();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    final horizontalAnchor = _alignRight ? 1.0 : -1.0;
    final targetAnchor = Alignment(horizontalAnchor, _openAbove ? -1 : 1);
    final followerAnchor = Alignment(horizontalAnchor, _openAbove ? 1 : -1);
    final offset = Offset(
      widget.offset.dx,
      _openAbove ? -widget.offset.dy : widget.offset.dy,
    );
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: _handleKey,
      child: OverlayPortal(
        controller: _portal,
        overlayChildBuilder: (context) => CompositedTransformFollower(
          link: _link,
          showWhenUnlinked: false,
          targetAnchor: targetAnchor,
          followerAnchor: followerAnchor,
          offset: offset,
          child: MouseRegion(
            onEnter: (_) => _onContentHover(true),
            onExit: (_) => _onContentHover(false),
            child: Focus(
              canRequestFocus: false,
              skipTraversal: true,
              onFocusChange: _onContentFocus,
              child: LumenOverlaySurface(
                width: _surfaceWidth,
                maxWidth: MediaQuery.sizeOf(context).width - 16,
                maxHeight: _surfaceMaxHeight,
                padding: EdgeInsets.all(theme.spacing.md),
                child: widget.content,
              ),
            ),
          ),
        ),
        child: CompositedTransformTarget(
          key: _targetKey,
          link: _link,
          child: MouseRegion(
            onEnter: (_) => _onTriggerHover(true),
            onExit: (_) => _onTriggerHover(false),
            child: Focus(
              focusNode: _focusNode,
              onFocusChange: _onFocus,
              child: widget.trigger,
            ),
          ),
        ),
      ),
    );
  }
}

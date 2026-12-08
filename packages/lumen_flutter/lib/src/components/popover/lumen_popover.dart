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
  });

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
  final FocusNode _triggerFocus = FocusNode(debugLabel: 'Lumen popover trigger');
  bool _open = false;

  void _toggle() {
    if (_open) {
      _close();
    } else {
      _portal.show();
      setState(() => _open = true);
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
  void dispose() {
    _triggerFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    final mediaQuery = MediaQuery.of(context);
    final availableHeight = (mediaQuery.size.height -
            mediaQuery.viewInsets.vertical -
            24)
        .clamp(0.0, double.infinity)
        .toDouble();
    return Focus(
      // Key handling belongs to this ancestor, not a separate traversal stop.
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
              targetAnchor: Alignment.bottomLeft,
              followerAnchor: widget.alignment,
              offset: widget.offset,
              child: LumenOverlaySurface(
                width: widget.width,
                maxWidth: MediaQuery.sizeOf(context).width - 24,
                maxHeight: availableHeight * 0.7,
                padding: EdgeInsets.all(theme.spacing.sm),
                child: widget.content,
              ),
            ),
          ],
        ),
        child: CompositedTransformTarget(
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

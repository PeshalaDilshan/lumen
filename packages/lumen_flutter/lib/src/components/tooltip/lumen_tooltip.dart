import 'package:flutter/widgets.dart';

import '../../foundation/lumen_overlay_surface.dart';
import '../../foundation/lumen_theme.dart';

/// A compact, non-interactive label shown while its target is hovered or held.
class LumenTooltip extends StatefulWidget {
  const LumenTooltip({
    required this.message,
    required this.child,
    this.waitDuration = const Duration(milliseconds: 500),
    this.showDuration = const Duration(seconds: 3),
    this.preferBelow = false,
    super.key,
  });

  final String message;
  final Widget child;
  final Duration waitDuration;
  final Duration showDuration;
  final bool preferBelow;

  @override
  State<LumenTooltip> createState() => _LumenTooltipState();
}

class _LumenTooltipState extends State<LumenTooltip> {
  final OverlayPortalController _portal = OverlayPortalController();
  final LayerLink _link = LayerLink();
  bool _visible = false;
  bool _hovering = false;
  bool _focused = false;
  bool _pressed = false;
  int _generation = 0;

  Future<void> _showAfterDelay() async {
    final generation = ++_generation;
    await Future<void>.delayed(widget.waitDuration);
    if (!mounted || generation != _generation) return;
    if (_hovering || _focused || _pressed) {
      _portal.show();
      setState(() => _visible = true);
    }
  }

  Future<void> _hideAfterDelay() async {
    final generation = ++_generation;
    await Future<void>.delayed(widget.showDuration);
    if (!mounted || generation != _generation) return;
    if (!_hovering && !_focused && !_pressed) _hide();
  }

  void _hide() {
    if (!_visible) return;
    _portal.hide();
    setState(() => _visible = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    return OverlayPortal(
      controller: _portal,
      overlayChildBuilder: (context) => CompositedTransformFollower(
        link: _link,
        showWhenUnlinked: false,
        targetAnchor:
            widget.preferBelow ? Alignment.bottomCenter : Alignment.topCenter,
        followerAnchor:
            widget.preferBelow ? Alignment.topCenter : Alignment.bottomCenter,
        offset: Offset(0, widget.preferBelow ? 8 : -8),
        child: IgnorePointer(
          child: LumenOverlaySurface(
            maxWidth: 280,
            padding: EdgeInsets.symmetric(
              horizontal: theme.spacing.sm,
              vertical: theme.spacing.xs,
            ),
            borderRadius: BorderRadius.circular(theme.radius.sm),
            elevation: 1,
            child: DefaultTextStyle(
              style: theme.typography.label.copyWith(
                color: theme.colors.surfaceForeground,
              ),
              child: Text(widget.message),
            ),
          ),
        ),
      ),
      child: CompositedTransformTarget(
        link: _link,
        child: Semantics(
          tooltip: widget.message,
          child: FocusableActionDetector(
            onShowFocusHighlight: (value) {
              _focused = value;
              if (value) {
                _showAfterDelay();
              } else {
                _hideAfterDelay();
              }
            },
            child: MouseRegion(
              onEnter: (_) {
                _hovering = true;
                _showAfterDelay();
              },
              onExit: (_) {
                _hovering = false;
                _hideAfterDelay();
              },
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onLongPressStart: (_) {
                  _pressed = true;
                  _showAfterDelay();
                },
                onLongPressEnd: (_) {
                  _pressed = false;
                  _hideAfterDelay();
                },
                child: widget.child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

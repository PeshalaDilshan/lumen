import 'package:flutter/widgets.dart';

import '../../foundation/lumen_overlay_surface.dart';
import '../../foundation/lumen_theme.dart';
import '../focus_trap/lumen_focus_trap.dart';
import '../sheet/lumen_sheet.dart';

/// Caller-owned open/close state for [LumenDrawer].
class LumenDrawerController extends ChangeNotifier {
  LumenDrawerController({bool isOpen = false}) : _isOpen = isOpen;

  bool _isOpen;
  bool get isOpen => _isOpen;

  void open() {
    if (_isOpen) return;
    _isOpen = true;
    notifyListeners();
  }

  void close() {
    if (!_isOpen) return;
    _isOpen = false;
    notifyListeners();
  }

  void toggle() => _isOpen ? close() : open();
}

/// An adaptive side panel that leaves routing and application state to its
/// caller.
class LumenDrawer extends StatefulWidget {
  const LumenDrawer({
    required this.child,
    required this.drawer,
    this.controller,
    this.side = LumenSheetSide.left,
    this.width = 320,
    this.modal = true,
    this.semanticLabel = 'Navigation drawer',
    super.key,
  }) : assert(width > 0);

  final Widget child;
  final Widget drawer;
  final LumenDrawerController? controller;
  final LumenSheetSide side;
  final double width;
  final bool modal;
  final String semanticLabel;

  @override
  State<LumenDrawer> createState() => _LumenDrawerState();
}

class _LumenDrawerState extends State<LumenDrawer> {
  late bool _localOpen = false;

  bool get _isOpen => widget.controller?.isOpen ?? _localOpen;

  @override
  void initState() {
    super.initState();
    widget.controller?.addListener(_handleController);
  }

  @override
  void didUpdateWidget(covariant LumenDrawer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.removeListener(_handleController);
      widget.controller?.addListener(_handleController);
    }
  }

  void _handleController() => setState(() {});

  @override
  void dispose() {
    widget.controller?.removeListener(_handleController);
    super.dispose();
  }

  void _close() {
    if (widget.controller != null) {
      widget.controller!.close();
    } else if (_localOpen) {
      setState(() => _localOpen = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    final alignment = widget.side == LumenSheetSide.left
        ? AlignmentDirectional.centerStart
        : AlignmentDirectional.centerEnd;
    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        if (_isOpen && widget.modal)
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _close,
              child: const ColoredBox(color: Color(0x66000000)),
            ),
          ),
        if (_isOpen)
          Align(
            alignment: alignment,
            child: LumenFocusTrap(
              onEscape: _close,
              child: Semantics(
                scopesRoute: true,
                namesRoute: true,
                label: widget.semanticLabel,
                explicitChildNodes: true,
                child: LumenOverlaySurface(
                  width: widget.width,
                  maxWidth: widget.width,
                  maxHeight: MediaQuery.sizeOf(context).height,
                  borderRadius: BorderRadius.only(
                    topRight: Radius.circular(
                      widget.side == LumenSheetSide.left ? theme.radius.lg : 0,
                    ),
                    bottomRight: Radius.circular(
                      widget.side == LumenSheetSide.left ? theme.radius.lg : 0,
                    ),
                    topLeft: Radius.circular(
                      widget.side == LumenSheetSide.right ? theme.radius.lg : 0,
                    ),
                    bottomLeft: Radius.circular(
                      widget.side == LumenSheetSide.right ? theme.radius.lg : 0,
                    ),
                  ),
                  child: AnimatedSlide(
                    offset: Offset.zero,
                    duration: theme.effectiveMotionDuration,
                    child: widget.drawer,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

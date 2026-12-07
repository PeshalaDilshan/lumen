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
  bool _isOpen = false;

  void _toggle() {
    if (_isOpen) {
      _close();
    } else {
      _controller.show();
      setState(() => _isOpen = true);
    }
  }

  void _close() {
    _controller.hide();
    if (mounted) setState(() => _isOpen = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    return OverlayPortal(
      controller: _controller,
      overlayChildBuilder: (context) => Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _close,
              child: const SizedBox.expand(),
            ),
          ),
          CompositedTransformFollower(
            link: _layerLink,
            showWhenUnlinked: false,
            targetAnchor: Alignment.bottomLeft,
            followerAnchor: Alignment.topLeft,
            offset: const Offset(0, 4),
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
              child: widget.menuBuilder(context, _close),
            ),
          ),
        ],
      ),
      child: CompositedTransformTarget(
        link: _layerLink,
        child: widget.builder(context, _isOpen, _toggle),
      ),
    );
  }
}

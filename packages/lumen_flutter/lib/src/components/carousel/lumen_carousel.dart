import 'package:flutter/widgets.dart';

import '../../foundation/lumen_theme.dart';
import '../button/lumen_button.dart';

/// A bounded swipeable collection with page semantics and optional controls.
///
/// The carousel owns its [PageController] only when one is not supplied.
class LumenCarousel extends StatefulWidget {
  const LumenCarousel({
    required this.children,
    required this.height,
    this.controller,
    this.initialPage = 0,
    this.scrollDirection = Axis.horizontal,
    this.onPageChanged,
    this.semanticLabel = 'Carousel',
    super.key,
  })  : assert(height > 0),
        assert(initialPage >= 0);

  final List<Widget> children;
  final double height;
  final PageController? controller;
  final int initialPage;
  final Axis scrollDirection;
  final ValueChanged<int>? onPageChanged;
  final String semanticLabel;

  @override
  State<LumenCarousel> createState() => _LumenCarouselState();
}

class _LumenCarouselState extends State<LumenCarousel> {
  late PageController _controller;
  late bool _ownsController;
  late int _currentPage;

  int get _lastPage => widget.children.length - 1;

  @override
  void initState() {
    super.initState();
    _currentPage = _clampPage(widget.initialPage);
    _useController(widget.controller);
  }

  int _clampPage(int page) {
    if (widget.children.isEmpty) return 0;
    return page.clamp(0, _lastPage).toInt();
  }

  void _useController(PageController? controller) {
    _ownsController = controller == null;
    _controller = controller ?? PageController(initialPage: _currentPage);
  }

  @override
  void didUpdateWidget(covariant LumenCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      final oldController = _controller;
      final disposeOldController = _ownsController;
      _useController(widget.controller);
      if (disposeOldController) oldController.dispose();
    }

    if (_currentPage > _lastPage) {
      _currentPage = _clampPage(_lastPage);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _controller.hasClients && widget.children.isNotEmpty) {
          _controller.jumpToPage(_currentPage);
        }
      });
    }
  }

  void _handlePageChanged(int page) {
    if (page != _currentPage) setState(() => _currentPage = page);
    widget.onPageChanged?.call(page);
  }

  void _movePage(int offset) {
    if (!_controller.hasClients || widget.children.isEmpty) return;
    final target = (_currentPage + offset).clamp(0, _lastPage).toInt();
    if (target == _currentPage) return;

    final theme = LumenTheme.of(context);
    _controller.animateToPage(
      target,
      duration: theme.effectiveMotionDuration,
      curve: theme.motion.standard,
    );
  }

  @override
  void dispose() {
    if (_ownsController) _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final count = widget.children.length;
    final current = count == 0 ? 0 : _currentPage;
    return Semantics(
      container: true,
      label: widget.semanticLabel,
      value: count == 0 ? 'No slides' : 'Slide ${current + 1} of $count',
      onIncrease: current < count - 1 ? () => _movePage(1) : null,
      onDecrease: current > 0 ? () => _movePage(-1) : null,
      child: SizedBox(
        height: widget.height,
        child: PageView(
          controller: _controller,
          scrollDirection: widget.scrollDirection,
          onPageChanged: _handlePageChanged,
          children: widget.children,
        ),
      ),
    );
  }
}

/// A semantic slide wrapper for use inside [LumenCarousel].
class LumenCarouselSlide extends StatelessWidget {
  const LumenCarouselSlide({
    required this.position,
    required this.total,
    required this.child,
    this.label,
    super.key,
  })  : assert(position > 0),
        assert(total > 0),
        assert(position <= total);

  final int position;
  final int total;
  final Widget child;
  final String? label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      value: 'Slide $position of $total',
      child: child,
    );
  }
}

/// A focusable carousel navigation control with an explicit accessible label.
class LumenCarouselControl extends StatelessWidget {
  const LumenCarouselControl({
    required this.semanticLabel,
    required this.icon,
    required this.onPressed,
    this.enabled = true,
    this.variant = LumenButtonVariant.outline,
    super.key,
  });

  final String semanticLabel;
  final Widget icon;
  final VoidCallback? onPressed;
  final bool enabled;
  final LumenButtonVariant variant;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      child: LumenButton(
        onPressed: enabled ? onPressed : null,
        variant: variant,
        child: ExcludeSemantics(child: icon),
      ),
    );
  }
}

/// Page indicators that remain keyboard-operable and announce their position.
class LumenCarouselIndicator extends StatelessWidget {
  const LumenCarouselIndicator({
    required this.page,
    required this.pageCount,
    required this.onPageChanged,
    super.key,
  })  : assert(pageCount >= 0),
        assert(pageCount == 0 || (page >= 0 && page < pageCount));

  final int page;
  final int pageCount;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context) {
    if (pageCount == 0) return const SizedBox.shrink();
    final theme = LumenTheme.of(context);
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: theme.spacing.xs,
      children: [
        for (var index = 0; index < pageCount; index++)
          Semantics(
            label: 'Go to slide ${index + 1} of $pageCount',
            selected: index == page,
            child: LumenButton(
              onPressed: index == page ? null : () => onPageChanged(index),
              variant: index == page
                  ? LumenButtonVariant.secondary
                  : LumenButtonVariant.ghost,
              size: LumenButtonSize.small,
              child: Text('${index + 1}'),
            ),
          ),
      ],
    );
  }
}

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../foundation/lumen_theme.dart';

/// Direction in which a [LumenResizable] split is arranged.
enum LumenResizableAxis { horizontal, vertical }

/// A two-panel split view with pointer and keyboard resizing.
///
/// The parent must provide a finite extent along the split axis. Set [ratio]
/// and [onChanged] for controlled sizing, or use [initialRatio] for internal
/// sizing. [handleExtent] includes the full interactive hit target.
class LumenResizable extends StatefulWidget {
  const LumenResizable({
    required this.first,
    required this.second,
    this.axis = LumenResizableAxis.horizontal,
    this.ratio,
    this.initialRatio = 0.5,
    this.minFirstExtent = 120,
    this.minSecondExtent = 120,
    this.handleExtent = 44,
    this.onChanged,
    this.semanticLabel = 'Resize panels',
    super.key,
  })  : assert(initialRatio > 0 && initialRatio < 1),
        assert(ratio == null || (ratio > 0 && ratio < 1)),
        assert(minFirstExtent >= 0),
        assert(minSecondExtent >= 0),
        assert(handleExtent >= 1);

  final Widget first;
  final Widget second;
  final LumenResizableAxis axis;
  final double? ratio;
  final double initialRatio;
  final double minFirstExtent;
  final double minSecondExtent;
  final double handleExtent;
  final ValueChanged<double>? onChanged;
  final String semanticLabel;

  @override
  State<LumenResizable> createState() => _LumenResizableState();
}

class _LumenResizableState extends State<LumenResizable> {
  late double _internalRatio = widget.initialRatio;
  bool _focused = false;
  bool _hovered = false;

  double get _ratio => widget.ratio ?? _internalRatio;

  void _setRatio(double value) {
    final next = value.clamp(0.0, 1.0).toDouble();
    if (widget.ratio == null) setState(() => _internalRatio = next);
    widget.onChanged?.call(next);
  }

  @override
  void didUpdateWidget(covariant LumenResizable oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.ratio == null &&
        widget.ratio == null &&
        oldWidget.initialRatio != widget.initialRatio) {
      _internalRatio = widget.initialRatio;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    final horizontal = widget.axis == LumenResizableAxis.horizontal;

    return LayoutBuilder(
      builder: (context, constraints) {
        final totalExtent =
            horizontal ? constraints.maxWidth : constraints.maxHeight;
        assert(
          totalExtent.isFinite,
          'LumenResizable requires a bounded parent along its split axis.',
        );
        if (!totalExtent.isFinite) return const SizedBox.shrink();

        final available = (totalExtent - widget.handleExtent)
            .clamp(0.0, double.infinity)
            .toDouble();
        final canResize = available > 0 &&
            available >= widget.minFirstExtent + widget.minSecondExtent;
        final minRatio = canResize ? widget.minFirstExtent / available : 0.0;
        final maxRatio =
            canResize ? 1 - widget.minSecondExtent / available : 1.0;
        final ratio = _ratio.clamp(minRatio, maxRatio).toDouble();
        final firstExtent = available * ratio;

        void changeBy(double delta) {
          if (!canResize || available <= 0) return;
          _setRatio((ratio + delta / available).clamp(minRatio, maxRatio));
        }

        KeyEventResult handleKey(FocusNode node, KeyEvent event) {
          if (event is! KeyDownEvent || !canResize) {
            return KeyEventResult.ignored;
          }
          final rtl = Directionality.of(context) == TextDirection.rtl;
          final decrease = horizontal
              ? (rtl
                  ? event.logicalKey == LogicalKeyboardKey.arrowRight
                  : event.logicalKey == LogicalKeyboardKey.arrowLeft)
              : event.logicalKey == LogicalKeyboardKey.arrowUp;
          final increase = horizontal
              ? (rtl
                  ? event.logicalKey == LogicalKeyboardKey.arrowLeft
                  : event.logicalKey == LogicalKeyboardKey.arrowRight)
              : event.logicalKey == LogicalKeyboardKey.arrowDown;
          if (decrease) {
            changeBy(-available * 0.02);
            return KeyEventResult.handled;
          }
          if (increase) {
            changeBy(available * 0.02);
            return KeyEventResult.handled;
          }
          if (event.logicalKey == LogicalKeyboardKey.home) {
            _setRatio(minRatio);
            return KeyEventResult.handled;
          }
          if (event.logicalKey == LogicalKeyboardKey.end) {
            _setRatio(maxRatio);
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        }

        final handle = Semantics(
          slider: true,
          label: widget.semanticLabel,
          value: '${(ratio * 100).round()} percent',
          increasedValue:
              '${((ratio + 0.02).clamp(minRatio, maxRatio) * 100).round()} percent',
          decreasedValue:
              '${((ratio - 0.02).clamp(minRatio, maxRatio) * 100).round()} percent',
          onIncrease: canResize ? () => changeBy(available * 0.02) : null,
          onDecrease: canResize ? () => changeBy(-available * 0.02) : null,
          child: ExcludeSemantics(
            child: Focus(
              onKeyEvent: handleKey,
              onFocusChange: (value) {
                if (_focused != value) setState(() => _focused = value);
              },
              child: MouseRegion(
                cursor: horizontal
                    ? SystemMouseCursors.resizeColumn
                    : SystemMouseCursors.resizeRow,
                onEnter: (_) => setState(() => _hovered = true),
                onExit: (_) => setState(() => _hovered = false),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onPanUpdate: canResize
                      ? (details) => changeBy(
                            horizontal
                                ? (Directionality.of(context) ==
                                        TextDirection.rtl
                                    ? -details.delta.dx
                                    : details.delta.dx)
                                : details.delta.dy,
                          )
                      : null,
                  child: SizedBox(
                    width: horizontal ? widget.handleExtent : null,
                    height: horizontal ? null : widget.handleExtent,
                    child: Center(
                      child: AnimatedContainer(
                        duration: theme.effectiveMotionDuration,
                        width: horizontal ? 3 : 36,
                        height: horizontal ? 36 : 3,
                        decoration: BoxDecoration(
                          color: _focused || _hovered
                              ? theme.colors.focus
                              : theme.colors.border,
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );

        if (horizontal) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(width: firstExtent, child: widget.first),
              handle,
              Expanded(child: widget.second),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(height: firstExtent, child: widget.first),
            handle,
            Expanded(child: widget.second),
          ],
        );
      },
    );
  }
}

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../foundation/lumen_theme.dart';

/// An accessible, theme-aware single-value slider.
class LumenSlider extends StatefulWidget {
  const LumenSlider({
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.enabled = true,
    this.semanticLabel,
    this.valueLabelBuilder,
    super.key,
  }) : assert(max > min),
       assert(value >= min && value <= max),
       assert(divisions == null || divisions > 0);

  final double value;
  final ValueChanged<double>? onChanged;
  final double min;
  final double max;
  final int? divisions;
  final bool enabled;
  final String? semanticLabel;
  final String Function(double value)? valueLabelBuilder;

  @override
  State<LumenSlider> createState() => _LumenSliderState();
}

class _LumenSliderState extends State<LumenSlider> {
  bool _focused = false;

  bool get _active => widget.enabled && widget.onChanged != null;

  double _normalise(double value) {
    final clamped = value.clamp(widget.min, widget.max).toDouble();
    final divisions = widget.divisions;
    if (divisions == null) return clamped;
    final step = (widget.max - widget.min) / divisions;
    return (widget.min + ((clamped - widget.min) / step).round() * step)
        .clamp(widget.min, widget.max)
        .toDouble();
  }

  void _setFromPosition(double dx, double width) {
    if (!_active || width <= 0) return;
    final direction = Directionality.of(context);
    final fraction = (dx / width).clamp(0.0, 1.0);
    final logicalFraction = direction == TextDirection.rtl
        ? 1 - fraction
        : fraction;
    final next = _normalise(
      widget.min + logicalFraction * (widget.max - widget.min),
    );
    if (next != widget.value) widget.onChanged!(next);
  }

  void _adjust(double direction) {
    if (!_active) return;
    final step = widget.divisions == null
        ? (widget.max - widget.min) / 100
        : (widget.max - widget.min) / widget.divisions!;
    widget.onChanged!(_normalise(widget.value + step * direction));
  }

  KeyEventResult _handleKey(FocusNode node, KeyEvent event) {
    if (!_active || event is! KeyDownEvent) return KeyEventResult.ignored;
    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowRight:
      case LogicalKeyboardKey.arrowUp:
        _adjust(
          Directionality.of(context) == TextDirection.rtl &&
                  event.logicalKey == LogicalKeyboardKey.arrowRight
              ? -1
              : 1,
        );
        return KeyEventResult.handled;
      case LogicalKeyboardKey.arrowLeft:
      case LogicalKeyboardKey.arrowDown:
        _adjust(
          Directionality.of(context) == TextDirection.rtl &&
                  event.logicalKey == LogicalKeyboardKey.arrowLeft
              ? 1
              : -1,
        );
        return KeyEventResult.handled;
      case LogicalKeyboardKey.home:
        widget.onChanged!(widget.min);
        return KeyEventResult.handled;
      case LogicalKeyboardKey.end:
        widget.onChanged!(widget.max);
        return KeyEventResult.handled;
      default:
        return KeyEventResult.ignored;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    final colors = theme.colors;
    final fraction = ((widget.value - widget.min) / (widget.max - widget.min))
        .clamp(0.0, 1.0)
        .toDouble();
    final valueLabel =
        widget.valueLabelBuilder?.call(widget.value) ??
        widget.value.toStringAsFixed(2);

    return Semantics(
      slider: true,
      enabled: _active,
      label: widget.semanticLabel,
      value: valueLabel,
      increasedValue: widget.valueLabelBuilder?.call(
        _normalise(
          widget.value + (widget.max - widget.min) / (widget.divisions ?? 100),
        ),
      ),
      decreasedValue: widget.valueLabelBuilder?.call(
        _normalise(
          widget.value - (widget.max - widget.min) / (widget.divisions ?? 100),
        ),
      ),
      onIncrease: _active ? () => _adjust(1) : null,
      onDecrease: _active ? () => _adjust(-1) : null,
      child: ExcludeSemantics(
        child: Focus(
          canRequestFocus: false,
          skipTraversal: true,
          onKeyEvent: _handleKey,
          child: FocusableActionDetector(
            enabled: _active,
            onShowFocusHighlight: (value) {
              if (_focused != value) setState(() => _focused = value);
            },
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth.isFinite
                    ? constraints.maxWidth
                    : 240.0;
                final thumbRadius = _focused ? 10.0 : 8.0;
                final usableWidth = (width - thumbRadius * 2)
                    .clamp(0.0, double.infinity)
                    .toDouble();

                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapDown: _active
                      ? (details) => _setFromPosition(
                          details.localPosition.dx - thumbRadius,
                          usableWidth,
                        )
                      : null,
                  onHorizontalDragUpdate: _active
                      ? (details) => _setFromPosition(
                          details.localPosition.dx - thumbRadius,
                          usableWidth,
                        )
                      : null,
                  child: SizedBox(
                    height: 44,
                    width: width,
                    child: Stack(
                      alignment: Alignment.centerLeft,
                      children: [
                        PositionedDirectional(
                          start: thumbRadius,
                          end: thumbRadius,
                          child: Container(
                            height: 4,
                            decoration: BoxDecoration(
                              color: colors.muted,
                              borderRadius: BorderRadius.circular(
                                theme.radius.full,
                              ),
                            ),
                          ),
                        ),
                        PositionedDirectional(
                          start: thumbRadius,
                          width: usableWidth * fraction,
                          child: Container(
                            height: 4,
                            decoration: BoxDecoration(
                              color: _active
                                  ? colors.primary
                                  : colors.mutedForeground,
                              borderRadius: BorderRadius.circular(
                                theme.radius.full,
                              ),
                            ),
                          ),
                        ),
                        PositionedDirectional(
                          start:
                              thumbRadius +
                              usableWidth * fraction -
                              thumbRadius,
                          child: AnimatedContainer(
                            duration: theme.effectiveMotionDuration,
                            width: thumbRadius * 2,
                            height: thumbRadius * 2,
                            decoration: BoxDecoration(
                              color: _active ? colors.surface : colors.muted,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: _focused
                                    ? colors.focus
                                    : _active
                                    ? colors.primary
                                    : colors.border,
                                width: _focused ? 2.5 : 2,
                              ),
                              boxShadow: theme.shadows.level1,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

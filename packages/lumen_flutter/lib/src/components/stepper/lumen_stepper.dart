import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../foundation/lumen_control_focus.dart';
import '../../foundation/lumen_theme.dart';

/// Visual and interaction state for a [LumenStep].
enum LumenStepState { indexed, complete, error, disabled }

/// A step and its associated content in a [LumenStepper].
class LumenStep {
  const LumenStep({
    required this.title,
    required this.content,
    this.subtitle,
    this.state = LumenStepState.indexed,
  });

  final Widget title;
  final Widget content;
  final Widget? subtitle;
  final LumenStepState state;

  bool get enabled => state != LumenStepState.disabled;
}

/// A controlled or locally managed vertical sequence of steps.
///
/// The stepper owns only active-step presentation. Applications own workflow
/// validation, persistence, navigation, and whether a step is complete.
class LumenStepper extends StatefulWidget {
  const LumenStepper({
    required this.steps,
    this.initialStep = 0,
    this.currentStep,
    this.onChanged,
    super.key,
  }) : assert(steps.length > 0);

  final List<LumenStep> steps;
  final int initialStep;
  final int? currentStep;
  final ValueChanged<int>? onChanged;

  @override
  State<LumenStepper> createState() => _LumenStepperState();
}

class _LumenStepperState extends State<LumenStepper> {
  late int _selectedStep;
  late List<FocusNode> _focusNodes;

  @override
  void initState() {
    super.initState();
    _selectedStep = _validIndex(widget.initialStep);
    _focusNodes = List.generate(widget.steps.length, (_) => FocusNode());
  }

  @override
  void didUpdateWidget(covariant LumenStepper oldWidget) {
    super.didUpdateWidget(oldWidget);
    _selectedStep = _validIndex(_selectedStep);
    if (oldWidget.steps.length != widget.steps.length) {
      final previous = _focusNodes;
      _focusNodes = List.generate(
        widget.steps.length,
        (index) => index < previous.length ? previous[index] : FocusNode(),
      );
      for (var index = widget.steps.length; index < previous.length; index++) {
        previous[index].dispose();
      }
    }
  }

  @override
  void dispose() {
    for (final node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  int get _activeStep {
    final requested = widget.currentStep ?? _selectedStep;
    return _validIndex(requested);
  }

  int _validIndex(int requested) {
    if (requested >= 0 &&
        requested < widget.steps.length &&
        widget.steps[requested].enabled) {
      return requested;
    }
    final firstEnabled = widget.steps.indexWhere((step) => step.enabled);
    return firstEnabled < 0 ? 0 : firstEnabled;
  }

  void _select(int index) {
    if (index < 0 ||
        index >= widget.steps.length ||
        !widget.steps[index].enabled ||
        index == _activeStep) {
      return;
    }
    if (widget.currentStep == null) {
      setState(() => _selectedStep = index);
    }
    widget.onChanged?.call(index);
  }

  void _moveFocus(int from, int direction) {
    for (var offset = 1; offset <= widget.steps.length; offset++) {
      final index = (from + direction * offset + widget.steps.length) %
          widget.steps.length;
      if (widget.steps[index].enabled) {
        _select(index);
        _focusNodes[index].requestFocus();
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    final active = _activeStep;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var index = 0; index < widget.steps.length; index++) ...[
          _LumenStepHeader(
            step: widget.steps[index],
            index: index,
            active: index == active,
            focusNode: _focusNodes[index],
            onPressed: () => _select(index),
            onKey: (key) {
              if (key == LogicalKeyboardKey.arrowDown) {
                _moveFocus(index, 1);
                return KeyEventResult.handled;
              }
              if (key == LogicalKeyboardKey.arrowUp) {
                _moveFocus(index, -1);
                return KeyEventResult.handled;
              }
              return KeyEventResult.ignored;
            },
          ),
          if (index == active)
            Padding(
              padding: EdgeInsets.only(
                left: 48,
                top: theme.spacing.sm,
                bottom: theme.spacing.lg,
              ),
              child: widget.steps[index].content,
            ),
        ],
      ],
    );
  }
}

class _LumenStepHeader extends StatelessWidget {
  const _LumenStepHeader({
    required this.step,
    required this.index,
    required this.active,
    required this.focusNode,
    required this.onPressed,
    required this.onKey,
  });

  final LumenStep step;
  final int index;
  final bool active;
  final FocusNode focusNode;
  final VoidCallback onPressed;
  final KeyEventResult Function(LogicalKeyboardKey key) onKey;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    final enabled = step.enabled;
    final foreground = !enabled
        ? theme.colors.mutedForeground
        : step.state == LumenStepState.error
            ? theme.colors.destructive
            : active || step.state == LumenStepState.complete
                ? theme.colors.primary
                : theme.colors.foreground;
    final marker = switch (step.state) {
      LumenStepState.complete => '✓',
      LumenStepState.error => '!',
      LumenStepState.indexed || LumenStepState.disabled => '${index + 1}',
    };

    return Semantics(
      button: true,
      enabled: enabled,
      selected: active,
      expanded: active,
      child: LumenControlFocus(
        focusNode: focusNode,
        enabled: enabled,
        onActivate: onPressed,
        borderRadius: theme.radius.md,
        onKeyEvent: (node, event) {
          if (event is KeyDownEvent) return onKey(event.logicalKey);
          return KeyEventResult.ignored;
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: enabled
              ? () {
                  focusNode.requestFocus();
                  onPressed();
                }
              : null,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: theme.spacing.sm,
              vertical: theme.spacing.xs,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: active ? foreground : theme.colors.surface,
                    border: Border.all(color: foreground),
                    shape: BoxShape.circle,
                  ),
                  child: SizedBox.square(
                    dimension: 32,
                    child: Center(
                      child: Text(
                        marker,
                        style: theme.typography.label.copyWith(
                          color: active
                              ? theme.colors.primaryForeground
                              : foreground,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: theme.spacing.md),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      DefaultTextStyle(
                        style: theme.typography.label.copyWith(
                          color: foreground,
                          fontWeight: FontWeight.w600,
                        ),
                        child: step.title,
                      ),
                      if (step.subtitle != null)
                        DefaultTextStyle(
                          style: theme.typography.body.copyWith(
                            color: theme.colors.mutedForeground,
                          ),
                          child: step.subtitle!,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

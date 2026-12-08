import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../foundation/lumen_control_focus.dart';
import '../../foundation/lumen_theme.dart';

/// A single option in a radio selection group.
class LumenRadio<T> extends StatelessWidget {
  const LumenRadio({
    required this.value,
    required this.groupValue,
    required this.onChanged,
    this.label,
    this.enabled = true,
    super.key,
  });

  final T value;
  final T? groupValue;
  final ValueChanged<T?>? onChanged;
  final Widget? label;
  final bool enabled;

  bool get _active => enabled && onChanged != null;

  void _select() {
    if (_active && value != groupValue) onChanged!(value);
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (!_active || event is! KeyDownEvent) return KeyEventResult.ignored;
    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowRight:
      case LogicalKeyboardKey.arrowDown:
        node.nextFocus();
        return KeyEventResult.handled;
      case LogicalKeyboardKey.arrowLeft:
      case LogicalKeyboardKey.arrowUp:
        node.previousFocus();
        return KeyEventResult.handled;
      default:
        return KeyEventResult.ignored;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    final selected = value == groupValue;
    return MergeSemantics(
      child: Semantics(
        inMutuallyExclusiveGroup: true,
        checked: selected,
        enabled: _active,
        child: LumenControlFocus(
          enabled: _active,
          onActivate: _select,
          onKeyEvent: _handleKeyEvent,
          borderRadius: theme.radius.full,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _active ? _select : null,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedContainer(
                      duration: theme.effectiveMotionDuration,
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: selected
                              ? (_active
                                  ? theme.colors.primary
                                  : theme.colors.mutedForeground)
                              : (_active
                                  ? theme.colors.input
                                  : theme.colors.border),
                          width: selected ? 5 : 1.5,
                        ),
                      ),
                    ),
                    if (label != null) ...[
                      SizedBox(width: theme.spacing.sm),
                      DefaultTextStyle(
                        style: theme.typography.body.copyWith(
                          color: _active
                              ? theme.colors.foreground
                              : theme.colors.mutedForeground,
                        ),
                        child: label!,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

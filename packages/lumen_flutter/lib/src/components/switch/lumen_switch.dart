import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../foundation/lumen_theme.dart';

/// A compact on/off control.
class LumenSwitch extends StatelessWidget {
  const LumenSwitch({
    required this.value,
    required this.onChanged,
    this.label,
    this.enabled = true,
    super.key,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final Widget? label;
  final bool enabled;

  bool get _active => enabled && onChanged != null;

  void _toggle() {
    if (_active) onChanged!(!value);
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (!_active || event is! KeyDownEvent) return KeyEventResult.ignored;
    if (event.logicalKey == LogicalKeyboardKey.space ||
        event.logicalKey == LogicalKeyboardKey.enter) {
      _toggle();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    return MergeSemantics(
      child: Semantics(
        toggled: value,
        enabled: _active,
        child: Focus(
          canRequestFocus: _active,
          onKeyEvent: _handleKeyEvent,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _active ? _toggle : null,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedContainer(
                      duration: theme.effectiveMotionDuration,
                      width: 38,
                      height: 22,
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: value
                            ? theme.colors.primary
                            : theme.colors.input,
                        borderRadius:
                            BorderRadius.circular(theme.radius.full),
                      ),
                      child: AnimatedAlign(
                        duration: theme.effectiveMotionDuration,
                        curve: theme.motion.standard,
                        alignment: value
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                          width: 18,
                          height: 18,
                          decoration: BoxDecoration(
                            color: theme.colors.surface,
                            shape: BoxShape.circle,
                          ),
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

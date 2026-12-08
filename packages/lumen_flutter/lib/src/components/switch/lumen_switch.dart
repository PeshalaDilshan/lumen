import 'package:flutter/widgets.dart';

import '../../foundation/lumen_control_focus.dart';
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

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    return MergeSemantics(
      child: Semantics(
        toggled: value,
        enabled: _active,
        child: LumenControlFocus(
          enabled: _active,
          onActivate: _toggle,
          borderRadius: theme.radius.full,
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
                        color: !_active
                            ? theme.colors.muted
                            : value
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
                            color: _active
                                ? theme.colors.surface
                                : theme.colors.mutedForeground,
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

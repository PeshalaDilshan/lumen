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

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    final active = enabled && onChanged != null;
    return Semantics(
      toggled: value,
      enabled: active,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: active ? () => onChanged!(!value) : null,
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
                borderRadius: BorderRadius.circular(theme.radius.full),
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
                  color: active
                      ? theme.colors.foreground
                      : theme.colors.mutedForeground,
                ),
                child: label!,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

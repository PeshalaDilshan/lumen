import 'package:flutter/widgets.dart';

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

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    final selected = value == groupValue;
    final active = enabled && onChanged != null;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      enabled: active,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: active && !selected ? () => onChanged!(value) : null,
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
                      ? theme.colors.primary
                      : theme.colors.input,
                  width: selected ? 5 : 1.5,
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

import 'package:flutter/widgets.dart';

import '../../foundation/lumen_theme.dart';

/// A compact checkbox with optional indeterminate state.
class LumenCheckbox extends StatelessWidget {
  const LumenCheckbox({
    required this.value,
    required this.onChanged,
    this.label,
    this.tristate = false,
    this.enabled = true,
    super.key,
  }) : assert(tristate || value != null);

  final bool? value;
  final ValueChanged<bool?>? onChanged;
  final Widget? label;
  final bool tristate;
  final bool enabled;

  void _toggle() {
    if (!enabled || onChanged == null) return;
    final next = value == null ? true : !value!;
    onChanged!(next);
  }

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    final selected = value == true;
    final active = enabled && onChanged != null;
    final color = selected
        ? theme.colors.primary
        : theme.colors.surface;
    final border = selected
        ? theme.colors.primary
        : theme.colors.input;

    return Semantics(
      checked: selected,
      inMutuallyExclusiveGroup: false,
      enabled: active,
      label: label is Text ? (label as Text).data : null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: active ? _toggle : null,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: theme.effectiveMotionDuration,
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(theme.radius.xs),
                border: Border.all(color: border),
              ),
              child: selected
                  ? CustomPaint(
                      painter: _CheckboxMarkPainter(
                        theme.colors.primaryForeground,
                      ),
                    )
                  : value == null && tristate
                      ? Center(
                          child: Container(
                            width: 8,
                            height: 2,
                            color: theme.colors.foreground,
                          ),
                        )
                      : null,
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

class _CheckboxMarkPainter extends CustomPainter {
  const _CheckboxMarkPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawPath(
      Path()
        ..moveTo(size.width * 0.23, size.height * 0.52)
        ..lineTo(size.width * 0.43, size.height * 0.72)
        ..lineTo(size.width * 0.78, size.height * 0.3),
      paint,
    );
  }

  @override
  bool shouldRepaint(_CheckboxMarkPainter oldDelegate) =>
      color != oldDelegate.color;
}

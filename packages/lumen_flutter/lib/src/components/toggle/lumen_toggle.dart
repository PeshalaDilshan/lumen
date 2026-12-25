import 'package:flutter/widgets.dart';

import '../../foundation/lumen_control_focus.dart';
import '../../foundation/lumen_theme.dart';

/// Visual treatment for [LumenToggle].
enum LumenToggleVariant { standard, outline }

/// A compact, accessible two-state button.
class LumenToggle extends StatelessWidget {
  const LumenToggle({
    required this.value,
    required this.onChanged,
    required this.child,
    this.variant = LumenToggleVariant.standard,
    this.enabled = true,
    this.semanticLabel,
    super.key,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final Widget child;
  final LumenToggleVariant variant;
  final bool enabled;
  final String? semanticLabel;

  bool get _active => enabled && onChanged != null;

  void _toggle() {
    if (_active) onChanged!(!value);
  }

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    final colors = theme.colors;
    final background = !_active
        ? colors.muted
        : value
            ? colors.accent
            : const Color(0x00000000);
    final foreground = !_active
        ? colors.mutedForeground
        : value
            ? colors.accentForeground
            : colors.foreground;

    return MergeSemantics(
      child: Semantics(
        button: true,
        toggled: value,
        enabled: _active,
        label: semanticLabel,
        child: LumenControlFocus(
          enabled: _active,
          onActivate: _toggle,
          borderRadius: theme.radius.md,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _active ? _toggle : null,
            child: AnimatedContainer(
              duration: theme.effectiveMotionDuration,
              curve: theme.motion.standard,
              constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
              padding: EdgeInsets.symmetric(
                horizontal: theme.spacing.md,
                vertical: theme.spacing.sm,
              ),
              decoration: BoxDecoration(
                color: background,
                borderRadius: BorderRadius.circular(theme.radius.md),
                border: variant == LumenToggleVariant.outline
                    ? Border.all(color: value ? colors.input : colors.border)
                    : null,
              ),
              child: IconTheme(
                data: IconThemeData(color: foreground, size: 18),
                child: DefaultTextStyle(
                  style: theme.typography.label.copyWith(color: foreground),
                  child: Center(child: child),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

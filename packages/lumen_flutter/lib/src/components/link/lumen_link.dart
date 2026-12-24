import 'package:flutter/widgets.dart';

import '../../foundation/lumen_control_focus.dart';
import '../../foundation/lumen_theme.dart';

/// A theme-aware, keyboard-operable link-like action.
///
/// `LumenLink` intentionally owns presentation and activation only. It does
/// not perform navigation; applications provide [onPressed] and decide what
/// the action means.
class LumenLink extends StatelessWidget {
  const LumenLink({
    required this.child,
    required this.onPressed,
    this.semanticLabel,
    this.autofocus = false,
    this.underline = true,
    super.key,
  });

  final Widget child;
  final VoidCallback? onPressed;
  final String? semanticLabel;
  final bool autofocus;
  final bool underline;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    final enabled = onPressed != null;
    final color = enabled ? theme.colors.primary : theme.colors.mutedForeground;
    final content = DefaultTextStyle(
      style: theme.typography.body.copyWith(
        color: color,
        decoration: underline ? TextDecoration.underline : TextDecoration.none,
      ),
      child: child,
    );

    return Semantics(
      link: true,
      enabled: enabled,
      label: semanticLabel,
      child: LumenControlFocus(
        enabled: enabled,
        onActivate: onPressed,
        borderRadius: theme.radius.xs,
        child: FocusableActionDetector(
          enabled: enabled,
          autofocus: autofocus,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onPressed,
            child: semanticLabel == null
                ? content
                : ExcludeSemantics(child: content),
          ),
        ),
      ),
    );
  }
}

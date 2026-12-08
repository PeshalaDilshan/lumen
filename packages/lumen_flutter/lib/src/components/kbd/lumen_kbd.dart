import 'package:flutter/widgets.dart';

import '../../foundation/lumen_theme.dart';

/// A visual keycap for documenting keyboard shortcuts.
class LumenKbd extends StatelessWidget {
  const LumenKbd({
    required this.label,
    this.semanticLabel,
    super.key,
  });

  final String label;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    return Semantics(
      label: semanticLabel ?? label,
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: theme.colors.muted,
            border: Border.all(color: theme.colors.border),
            borderRadius: BorderRadius.circular(theme.radius.sm),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: theme.spacing.xs,
              vertical: 2,
            ),
            child: Text(
              label,
              style: theme.typography.label.copyWith(
                color: theme.colors.foreground,
                fontFeatures: const [],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

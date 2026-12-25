import 'package:flutter/widgets.dart';

import '../../foundation/lumen_theme.dart';
import '../text_field/lumen_text_field.dart';

/// A compact, theme-aware control group for composing an input with addons.
///
/// The group owns the shared border and focus treatment. Set the embedded
/// control's own decoration to false so it does not draw a second border.
class LumenInputGroup extends StatefulWidget {
  const LumenInputGroup({
    required this.child,
    this.leading,
    this.trailing,
    this.header,
    this.footer,
    this.enabled = true,
    super.key,
  });

  /// Main control, typically a [LumenTextField] with its decoration disabled.
  final Widget child;

  /// Content placed before the control in reading order.
  final Widget? leading;

  /// Content placed after the control in reading order.
  final Widget? trailing;

  /// Optional full-width content above the control row.
  final Widget? header;

  /// Optional full-width content below the control row.
  final Widget? footer;

  /// Controls the group's enabled visual treatment. The child control must
  /// also be disabled through its own API.
  final bool enabled;

  @override
  State<LumenInputGroup> createState() => _LumenInputGroupState();
}

class _LumenInputGroupState extends State<LumenInputGroup> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    final colors = theme.colors;
    final borderColor = !widget.enabled
        ? colors.border
        : _focused
            ? colors.focus
            : colors.input;

    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onFocusChange: (value) => setState(() => _focused = value),
        child: AnimatedContainer(
          duration: theme.effectiveMotionDuration,
          curve: theme.motion.standard,
          decoration: BoxDecoration(
            color: widget.enabled ? colors.surface : colors.muted,
            borderRadius: BorderRadius.circular(theme.radius.md),
            border: Border.all(
              color: borderColor,
              width: _focused ? 1.5 : 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.header != null)
                Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    theme.spacing.md,
                    theme.spacing.sm,
                    theme.spacing.md,
                    theme.spacing.xs,
                  ),
                  child: widget.header,
                ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (widget.leading != null)
                    Padding(
                      padding: EdgeInsetsDirectional.only(
                        start: theme.spacing.md,
                        end: theme.spacing.sm,
                      ),
                      child: widget.leading,
                    ),
                  Expanded(child: widget.child),
                  if (widget.trailing != null)
                    Padding(
                      padding: EdgeInsetsDirectional.only(
                        start: theme.spacing.sm,
                        end: theme.spacing.md,
                      ),
                      child: widget.trailing,
                    ),
                ],
              ),
              if (widget.footer != null)
                Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    theme.spacing.md,
                    theme.spacing.xs,
                    theme.spacing.md,
                    theme.spacing.sm,
                  ),
                  child: widget.footer,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Text or custom content used as an input-group addon.
class LumenInputGroupAddon extends StatelessWidget {
  const LumenInputGroupAddon({
    required this.child,
    super.key,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);

    return DefaultTextStyle(
      style: theme.typography.label.copyWith(
        color: theme.colors.mutedForeground,
      ),
      child: IconTheme(
        data: IconThemeData(
          color: theme.colors.mutedForeground,
          size: 16,
        ),
        child: child,
      ),
    );
  }
}

import 'package:flutter/widgets.dart';

import '../../foundation/lumen_theme.dart';
import '../button/lumen_button.dart';
import '../separator/lumen_separator.dart';

/// A bounded, scrollable navigation panel with pinned header and footer slots.
///
/// The caller owns responsive presentation and any collapsed or open state.
class LumenSidebar extends StatelessWidget {
  const LumenSidebar({
    required this.content,
    this.header,
    this.footer,
    this.width = 264,
    super.key,
  }) : assert(width > 0);

  final Widget? header;
  final Widget content;
  final Widget? footer;
  final double width;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    return SizedBox(
      width: width,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.colors.surface,
          border: BorderDirectional(
            end: BorderSide(color: theme.colors.border),
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (header != null) header!,
              Expanded(
                child: SingleChildScrollView(child: content),
              ),
              if (footer != null) footer!,
            ],
          ),
        ),
      ),
    );
  }
}

/// A pinned, padded header for [LumenSidebar].
class LumenSidebarHeader extends StatelessWidget {
  const LumenSidebarHeader({required this.child, this.padding, super.key});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    return Padding(
      padding:
          padding ??
          EdgeInsets.fromLTRB(
            theme.spacing.md,
            theme.spacing.md,
            theme.spacing.md,
            theme.spacing.sm,
          ),
      child: child,
    );
  }
}

/// Adds standard insets to the scrollable sidebar content.
class LumenSidebarContent extends StatelessWidget {
  const LumenSidebarContent({required this.child, this.padding, super.key});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    return Padding(
      padding:
          padding ??
          EdgeInsets.symmetric(
            horizontal: theme.spacing.sm,
            vertical: theme.spacing.xs,
          ),
      child: child,
    );
  }
}

/// A pinned, padded footer for [LumenSidebar].
class LumenSidebarFooter extends StatelessWidget {
  const LumenSidebarFooter({required this.child, this.padding, super.key});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    return Container(
      padding: padding ?? EdgeInsets.all(theme.spacing.md),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: theme.colors.border)),
      ),
      child: child,
    );
  }
}

/// Groups related sidebar content with consistent vertical spacing.
class LumenSidebarGroup extends StatelessWidget {
  const LumenSidebarGroup({
    required this.children,
    this.spacing,
    super.key,
  });

  final List<Widget> children;
  final double? spacing;

  @override
  Widget build(BuildContext context) {
    final gap = spacing ?? LumenTheme.of(context).spacing.xs;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: LumenTheme.of(context).spacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var index = 0; index < children.length; index++) ...[
            if (index > 0) SizedBox(height: gap),
            children[index],
          ],
        ],
      ),
    );
  }
}

/// A semantic heading for a sidebar group.
class LumenSidebarGroupLabel extends StatelessWidget {
  const LumenSidebarGroupLabel({required this.child, this.padding, super.key});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    return Semantics(
      header: true,
      child: Padding(
        padding:
            padding ??
            EdgeInsetsDirectional.fromSTEB(
              theme.spacing.md,
              theme.spacing.xs,
              theme.spacing.md,
              theme.spacing.xs,
            ),
        child: DefaultTextStyle(
          style: theme.typography.label.copyWith(
            color: theme.colors.mutedForeground,
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Vertically groups navigation entries.
class LumenSidebarMenu extends StatelessWidget {
  const LumenSidebarMenu({
    required this.children,
    this.spacing,
    super.key,
  });

  final List<Widget> children;
  final double? spacing;

  @override
  Widget build(BuildContext context) {
    final gap = spacing ?? LumenTheme.of(context).spacing.xs;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var index = 0; index < children.length; index++) ...[
          if (index > 0) SizedBox(height: gap),
          children[index],
        ],
      ],
    );
  }
}

/// A full-width sidebar destination with selected and disabled semantics.
class LumenSidebarItem extends StatelessWidget {
  const LumenSidebarItem({
    required this.label,
    this.leading,
    this.trailing,
    this.selected = false,
    this.enabled = true,
    this.onPressed,
    super.key,
  });

  final Widget label;
  final Widget? leading;
  final Widget? trailing;
  final bool selected;
  final bool enabled;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      child: LumenButton(
        onPressed: enabled ? onPressed : null,
        variant: selected
            ? LumenButtonVariant.secondary
            : LumenButtonVariant.ghost,
        fullWidth: true,
        child: Row(
          children: [
            if (leading != null) ...[
              leading!,
              SizedBox(width: LumenTheme.of(context).spacing.sm),
            ],
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: label,
              ),
            ),
            if (trailing != null) ...[
              SizedBox(width: LumenTheme.of(context).spacing.sm),
              trailing!,
            ],
          ],
        ),
      ),
    );
  }
}

/// A theme-aware divider between sidebar groups.
class LumenSidebarSeparator extends StatelessWidget {
  const LumenSidebarSeparator({this.indent, super.key});

  final double? indent;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: theme.spacing.md),
      child: LumenSeparator(indent: indent ?? 0),
    );
  }
}

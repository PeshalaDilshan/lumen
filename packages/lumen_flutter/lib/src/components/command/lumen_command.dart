import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../foundation/lumen_overlay_surface.dart';
import '../../foundation/lumen_theme.dart';
import '../selection/lumen_menu_item.dart';
import '../text_field/lumen_text_field.dart';

/// An actionable entry in a [LumenCommand] palette.
class LumenCommandItem {
  const LumenCommandItem({
    required this.label,
    this.keywords = const [],
    this.shortcut,
    this.trailing,
    this.enabled = true,
    this.onSelected,
  });

  final String label;
  final List<String> keywords;
  final Widget? shortcut;
  final Widget? trailing;
  final bool enabled;
  final VoidCallback? onSelected;
}

/// A labeled collection of command entries.
class LumenCommandGroup {
  const LumenCommandGroup({
    this.heading,
    required this.items,
  });

  final String? heading;
  final List<LumenCommandItem> items;
}

/// A searchable, keyboard-navigable command palette surface.
///
/// The widget does not present a route or manage global shortcuts. Place it
/// inside [LumenDialog] or another overlay when modal presentation is needed.
class LumenCommand extends StatefulWidget {
  const LumenCommand({
    required this.groups,
    this.placeholder = 'Type a command or search...',
    this.empty,
    this.onSelected,
    this.onEscape,
    this.autofocus = true,
    this.width = 560,
    this.maxHeight = 420,
    this.semanticLabel = 'Command menu',
    super.key,
  })  : assert(width > 0),
        assert(maxHeight > 0);

  final List<LumenCommandGroup> groups;
  final String placeholder;
  final Widget? empty;
  final ValueChanged<LumenCommandItem>? onSelected;
  final VoidCallback? onEscape;
  final bool autofocus;
  final double width;
  final double maxHeight;
  final String semanticLabel;

  @override
  State<LumenCommand> createState() => _LumenCommandState();
}

class _LumenCommandState extends State<LumenCommand> {
  late final TextEditingController _controller = TextEditingController();
  String _query = '';

  List<LumenCommandGroup> get _filteredGroups {
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) {
      return widget.groups
          .where((group) => group.items.isNotEmpty)
          .toList(growable: false);
    }

    return widget.groups
        .map((group) {
          final matches = group.items.where((item) {
            final searchable = <String>[item.label, ...item.keywords]
                .join(' ')
                .toLowerCase();
            return searchable.contains(query);
          }).toList(growable: false);
          return LumenCommandGroup(
            heading: group.heading,
            items: matches,
          );
        })
        .where((group) => group.items.isNotEmpty)
        .toList(growable: false);
  }

  void _select(LumenCommandItem item) {
    if (!item.enabled) return;
    item.onSelected?.call();
    widget.onSelected?.call(item);
  }

  KeyEventResult _handleKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;

    if (event.logicalKey == LogicalKeyboardKey.escape) {
      widget.onEscape?.call();
      return widget.onEscape == null
          ? KeyEventResult.ignored
          : KeyEventResult.handled;
    }

    if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
      FocusScope.of(context).nextFocus();
      return KeyEventResult.handled;
    }

    if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
      FocusScope.of(context).previousFocus();
      return KeyEventResult.handled;
    }

    return KeyEventResult.ignored;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    final groups = _filteredGroups;
    final results = <Widget>[];
    var focusIndex = 0;

    for (final group in groups) {
      if (group.heading != null) {
        results.add(
          Padding(
            padding: EdgeInsets.fromLTRB(
              theme.spacing.sm,
              theme.spacing.md,
              theme.spacing.sm,
              theme.spacing.xs,
            ),
            child: Text(
              group.heading!,
              style: theme.typography.label.copyWith(
                color: theme.colors.mutedForeground,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        );
      }

      for (final item in group.items) {
        final index = focusIndex++;
        results.add(
          LumenMenuItem(
            index: index,
            enabled: item.enabled,
            autofocus: false,
            onPressed: () => _select(item),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    item.label,
                    style: theme.typography.body.copyWith(
                      color: item.enabled
                          ? theme.colors.foreground
                          : theme.colors.mutedForeground,
                    ),
                  ),
                ),
                if (item.shortcut != null) ...[
                  SizedBox(width: theme.spacing.md),
                  item.shortcut!,
                ],
                if (item.trailing != null) ...[
                  SizedBox(width: theme.spacing.sm),
                  item.trailing!,
                ],
              ],
            ),
          ),
        );
      }
    }

    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: _handleKey,
      child: LumenOverlaySurface(
        width: widget.width,
        maxWidth: MediaQuery.sizeOf(context).width - 24,
        maxHeight: widget.maxHeight,
        padding: EdgeInsets.all(theme.spacing.sm),
        child: Semantics(
          container: true,
          explicitChildNodes: true,
          label: widget.semanticLabel,
          child: FocusTraversalGroup(
            child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FocusTraversalOrder(
                order: const NumericFocusOrder(-1),
                child: LumenTextField(
                  controller: _controller,
                  label: 'Search commands',
                  showLabel: false,
                  placeholder: widget.placeholder,
                  autofocus: widget.autofocus,
                  onChanged: (value) => setState(() => _query = value),
                  onSubmitted: (_) {
                    for (final group in groups) {
                      for (final item in group.items) {
                        if (item.enabled) {
                          _select(item);
                          return;
                        }
                      }
                    }
                  },
                ),
              ),
              SizedBox(height: theme.spacing.sm),
              Flexible(
                child: groups.isEmpty
                    ? Center(
                        child: Padding(
                          padding: EdgeInsets.all(theme.spacing.lg),
                          child: widget.empty ??
                              Text(
                                'No results found.',
                                style: theme.typography.body.copyWith(
                                  color: theme.colors.mutedForeground,
                                ),
                              ),
                        ),
                      )
                    : SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: results,
                        ),
                      ),
              ),
            ],
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/widgets.dart';

import '../../foundation/lumen_theme.dart';
import '../select/lumen_select.dart';
import '../selection/lumen_menu_anchor.dart';
import '../text_field/lumen_text_field.dart';

/// A searchable single-value selector.
class LumenCombobox<T> extends StatefulWidget {
  const LumenCombobox({
    required this.options,
    required this.onChanged,
    this.value,
    this.placeholder = 'Select an option',
    this.searchPlaceholder = 'Search options...',
    this.emptyText = 'No results found',
    this.enabled = true,
    this.width,
    super.key,
  });

  final List<LumenSelectOption<T>> options;
  final ValueChanged<T?>? onChanged;
  final T? value;
  final String placeholder;
  final String searchPlaceholder;
  final String emptyText;
  final bool enabled;
  final double? width;

  @override
  State<LumenCombobox<T>> createState() => _LumenComboboxState<T>();
}

class _LumenComboboxState<T> extends State<LumenCombobox<T>> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    final selected = _findSelected();
    final filtered = widget.options.where((option) {
      return option.label.toLowerCase().contains(_query.trim().toLowerCase());
    }).toList(growable: false);

    return Opacity(
      opacity: widget.enabled ? 1 : 0.55,
      child: LumenMenuAnchor(
        width: widget.width,
        builder: (context, isOpen, toggle) => GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.enabled && widget.onChanged != null ? toggle : null,
          child: Container(
            constraints: const BoxConstraints(minHeight: 44),
            padding: EdgeInsets.symmetric(
              horizontal: theme.spacing.md,
              vertical: theme.spacing.sm,
            ),
            decoration: BoxDecoration(
              color: theme.colors.surface,
              border: Border.all(
                color: isOpen ? theme.colors.focus : theme.colors.input,
              ),
              borderRadius: BorderRadius.circular(theme.radius.md),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    selected?.label ?? widget.placeholder,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.typography.body.copyWith(
                      color: selected == null
                          ? theme.colors.mutedForeground
                          : theme.colors.foreground,
                    ),
                  ),
                ),
                Text('⌕', style: theme.typography.title),
              ],
            ),
          ),
        ),
        menuBuilder: (context, close) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: EdgeInsets.all(theme.spacing.sm),
              child: LumenTextField(
                controller: _searchController,
                placeholder: widget.searchPlaceholder,
                onChanged: (value) => setState(() => _query = value),
              ),
            ),
            const SizedBox(height: 2),
            Flexible(
              child: filtered.isEmpty
                  ? Padding(
                      padding: EdgeInsets.all(theme.spacing.md),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          widget.emptyText,
                          style: theme.typography.body.copyWith(
                            color: theme.colors.mutedForeground,
                          ),
                        ),
                      ),
                    )
                  : SingleChildScrollView(
                      padding: EdgeInsets.only(
                        left: theme.spacing.xs,
                        right: theme.spacing.xs,
                        bottom: theme.spacing.xs,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (final option in filtered)
                            _ComboboxOption<T>(
                              option: option,
                              selected: option.value == widget.value,
                              onTap: option.enabled
                                  ? () {
                                      widget.onChanged?.call(option.value);
                                      _searchController.clear();
                                      setState(() => _query = '');
                                      close();
                                    }
                                  : null,
                            ),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  LumenSelectOption<T>? _findSelected() {
    for (final option in widget.options) {
      if (option.value == widget.value) return option;
    }
    return null;
  }
}

class _ComboboxOption<T> extends StatefulWidget {
  const _ComboboxOption({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final LumenSelectOption<T> option;
  final bool selected;
  final VoidCallback? onTap;

  @override
  State<_ComboboxOption<T>> createState() => _ComboboxOptionState<T>();
}

class _ComboboxOptionState<T> extends State<_ComboboxOption<T>> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 40),
          padding: EdgeInsets.symmetric(
            horizontal: theme.spacing.sm,
            vertical: theme.spacing.xs,
          ),
          decoration: BoxDecoration(
            color: _hovered ? theme.colors.accent : const Color(0x00000000),
            borderRadius: BorderRadius.circular(theme.radius.sm),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  widget.option.label,
                  style: theme.typography.body.copyWith(
                    color: widget.option.enabled
                        ? theme.colors.foreground
                        : theme.colors.mutedForeground,
                  ),
                ),
              ),
              if (widget.selected)
                Text('✓', style: theme.typography.body.copyWith(
                  color: theme.colors.primary,
                )),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/widgets.dart';

import '../../foundation/lumen_theme.dart';
import '../selection/lumen_menu_anchor.dart';

/// An option displayed by [LumenSelect] and [LumenCombobox].
class LumenSelectOption<T> {
  const LumenSelectOption({
    required this.value,
    required this.label,
    this.enabled = true,
    this.leading,
  });

  final T value;
  final String label;
  final bool enabled;
  final Widget? leading;
}

/// A themed, single-value selector.
class LumenSelect<T> extends StatelessWidget {
  const LumenSelect({
    required this.options,
    required this.onChanged,
    this.value,
    this.placeholder = 'Select an option',
    this.enabled = true,
    this.width,
    super.key,
  });

  final List<LumenSelectOption<T>> options;
  final ValueChanged<T?>? onChanged;
  final T? value;
  final String placeholder;
  final bool enabled;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    final selected = _selectedOption(options, value);
    return Opacity(
      opacity: enabled ? 1 : 0.55,
      child: LumenMenuAnchor(
        width: width,
        builder: (context, isOpen, toggle) => GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: enabled && onChanged != null ? toggle : null,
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
                    selected?.label ?? placeholder,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.typography.body.copyWith(
                      color: selected == null
                          ? theme.colors.mutedForeground
                          : theme.colors.foreground,
                    ),
                  ),
                ),
                SizedBox(width: theme.spacing.sm),
                Text(
                  isOpen ? '⌃' : '⌄',
                  style: theme.typography.title.copyWith(
                    color: theme.colors.mutedForeground,
                  ),
                ),
              ],
            ),
          ),
        ),
        menuBuilder: (context, close) => _SelectOptionList<T>(
          options: options,
          selectedValue: value,
          onSelected: (option) {
            onChanged?.call(option.value);
            close();
          },
        ),
      ),
    );
  }
}

LumenSelectOption<T>? _selectedOption<T>(
  List<LumenSelectOption<T>> options,
  T? value,
) {
  for (final option in options) {
    if (option.value == value) return option;
  }
  return null;
}

class _SelectOptionList<T> extends StatelessWidget {
  const _SelectOptionList({
    required this.options,
    required this.selectedValue,
    required this.onSelected,
  });

  final List<LumenSelectOption<T>> options;
  final T? selectedValue;
  final ValueChanged<LumenSelectOption<T>> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    if (options.isEmpty) {
      return Padding(
        padding: EdgeInsets.all(theme.spacing.md),
        child: Text(
          'No options available',
          style: theme.typography.body.copyWith(
            color: theme.colors.mutedForeground,
          ),
        ),
      );
    }
    return SingleChildScrollView(
      padding: EdgeInsets.all(theme.spacing.xs),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final option in options)
            _SelectOptionTile<T>(
              option: option,
              selected: option.value == selectedValue,
              onTap: option.enabled ? () => onSelected(option) : null,
            ),
        ],
      ),
    );
  }
}

class _SelectOptionTile<T> extends StatefulWidget {
  const _SelectOptionTile({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final LumenSelectOption<T> option;
  final bool selected;
  final VoidCallback? onTap;

  @override
  State<_SelectOptionTile<T>> createState() => _SelectOptionTileState<T>();
}

class _SelectOptionTileState<T> extends State<_SelectOptionTile<T>> {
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
              if (widget.option.leading != null) ...[
                widget.option.leading!,
                SizedBox(width: theme.spacing.sm),
              ],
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
                Text(
                  '✓',
                  style: theme.typography.body.copyWith(
                    color: theme.colors.primary,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

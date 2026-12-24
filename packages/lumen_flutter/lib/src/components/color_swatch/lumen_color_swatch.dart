import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../foundation/lumen_control_focus.dart';
import '../../foundation/lumen_theme.dart';

/// A named color choice in a [LumenColorSwatchGroup].
class LumenColorSwatchOption<T> {
  const LumenColorSwatchOption({
    required this.value,
    required this.color,
    required this.label,
  });

  final T value;
  final Color color;
  final String label;
}

/// A controlled, keyboard-operable group for choosing from named colors.
class LumenColorSwatchGroup<T> extends StatelessWidget {
  const LumenColorSwatchGroup({
    required this.options,
    required this.value,
    required this.onChanged,
    this.semanticLabel = 'Color',
    this.enabled = true,
    this.spacing = 4,
    super.key,
  }) : assert(spacing >= 0);

  final List<LumenColorSwatchOption<T>> options;
  final T? value;
  final ValueChanged<T>? onChanged;
  final String semanticLabel;
  final bool enabled;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: FocusTraversalGroup(
        child: Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (var index = 0; index < options.length; index++)
              LumenColorSwatch(
                option: options[index],
                selected: options[index].value == value,
                enabled: enabled && onChanged != null,
                onSelected: () => onChanged?.call(options[index].value),
                onKeyEvent: (node, event) {
                  if (event is! KeyDownEvent) return KeyEventResult.ignored;
                  final nextIndex = switch (event.logicalKey) {
                    LogicalKeyboardKey.arrowRight ||
                    LogicalKeyboardKey.arrowDown =>
                      index + 1,
                    LogicalKeyboardKey.arrowLeft ||
                    LogicalKeyboardKey.arrowUp =>
                      index - 1,
                    _ => index,
                  };
                  if (nextIndex == index ||
                      nextIndex < 0 ||
                      nextIndex >= options.length) {
                    return KeyEventResult.ignored;
                  }
                  if (nextIndex > index) {
                    node.nextFocus();
                  } else {
                    node.previousFocus();
                  }
                  onChanged?.call(options[nextIndex].value);
                  return KeyEventResult.handled;
                },
              ),
          ],
        ),
      ),
    );
  }
}

/// An accessible, selectable circular color option.
class LumenColorSwatch<T> extends StatelessWidget {
  const LumenColorSwatch({
    required this.option,
    required this.selected,
    required this.enabled,
    required this.onSelected,
    this.onKeyEvent,
    super.key,
  });

  final LumenColorSwatchOption<T> option;
  final bool selected;
  final bool enabled;
  final VoidCallback onSelected;
  final KeyEventResult Function(FocusNode node, KeyEvent event)? onKeyEvent;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    final active = enabled;
    return MergeSemantics(
      child: Semantics(
        inMutuallyExclusiveGroup: true,
        checked: selected,
        enabled: active,
        label: option.label,
        child: LumenControlFocus(
          enabled: active,
          onActivate: onSelected,
          onKeyEvent: onKeyEvent,
          borderRadius: theme.radius.full,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: active ? onSelected : null,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
              child: Center(
                child: AnimatedContainer(
                  duration: theme.effectiveMotionDuration,
                  width: 28,
                  height: 28,
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: selected
                          ? theme.colors.primary
                          : theme.colors.border,
                      width: selected ? 2 : 1,
                    ),
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: option.color,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: theme.colors.border.withValues(alpha: 0.45),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../foundation/lumen_theme.dart';
import '../button/lumen_button.dart';

/// Compact, controlled pagination for paged content.
class LumenPagination extends StatelessWidget {
  const LumenPagination({
    required this.page,
    required this.pageCount,
    required this.onPageChanged,
    this.maxVisiblePages = 7,
    this.showFirstLast = false,
    this.semanticLabel = 'Pagination',
    super.key,
  })  : assert(pageCount > 0),
        assert(page >= 1 && page <= pageCount),
        assert(maxVisiblePages >= 5);

  final int page;
  final int pageCount;
  final ValueChanged<int> onPageChanged;
  final int maxVisiblePages;
  final bool showFirstLast;
  final String semanticLabel;

  List<int?> _visiblePages() {
    if (pageCount <= maxVisiblePages) {
      return List<int?>.generate(pageCount, (index) => index + 1);
    }

    final window = math.max(1, (maxVisiblePages - 3) ~/ 2).toInt();
    var start = math.max(2, page - window).toInt();
    var end = math.min(pageCount - 1, page + window).toInt();

    if (page <= window + 2) {
      start = 2;
      end = math.min(pageCount - 1, maxVisiblePages - 1).toInt();
    } else if (page >= pageCount - window - 1) {
      end = pageCount - 1;
      start = math.max(2, pageCount - maxVisiblePages + 2).toInt();
    }

    final result = <int?>[1];
    if (start > 2) result.add(null);
    for (var value = start; value <= end; value++) {
      result.add(value);
    }
    if (end < pageCount - 1) result.add(null);
    result.add(pageCount);
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    final controls = <Widget>[];

    if (showFirstLast) {
      controls.add(
        _PaginationButton(
          label: 'First page',
          text: '«',
          enabled: page > 1,
          onPressed: () => onPageChanged(1),
        ),
      );
    }
    controls.add(
      _PaginationButton(
        label: 'Previous page',
        text: '‹',
        enabled: page > 1,
        onPressed: () => onPageChanged(page - 1),
      ),
    );

    for (final value in _visiblePages()) {
      if (value == null) {
        controls.add(
          SizedBox(
            width: 32,
            height: 44,
            child: Center(
              child: Text(
                '…',
                style: theme.typography.label.copyWith(
                  color: theme.colors.mutedForeground,
                ),
              ),
            ),
          ),
        );
      } else {
        controls.add(
          _PaginationButton(
            label: value == page ? 'Page $value, current page' : 'Page $value',
            text: '$value',
            enabled: value != page,
            selected: value == page,
            onPressed: () => onPageChanged(value),
          ),
        );
      }
    }

    controls.add(
      _PaginationButton(
        label: 'Next page',
        text: '›',
        enabled: page < pageCount,
        onPressed: () => onPageChanged(page + 1),
      ),
    );
    if (showFirstLast) {
      controls.add(
        _PaginationButton(
          label: 'Last page',
          text: '»',
          enabled: page < pageCount,
          onPressed: () => onPageChanged(pageCount),
        ),
      );
    }

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: theme.spacing.xs,
        runSpacing: theme.spacing.xs,
        children: controls,
      ),
    );
  }
}

class _PaginationButton extends StatelessWidget {
  const _PaginationButton({
    required this.label,
    required this.text,
    required this.enabled,
    required this.onPressed,
    this.selected = false,
  });

  final String label;
  final String text;
  final bool enabled;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      button: true,
      selected: selected,
      enabled: selected || enabled,
      onTap: enabled ? onPressed : null,
      child: ExcludeSemantics(
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 44),
          child: LumenButton(
            onPressed: enabled ? onPressed : null,
            variant: selected
                ? LumenButtonVariant.secondary
                : LumenButtonVariant.ghost,
            size: LumenButtonSize.small,
            child: Text(text),
          ),
        ),
      ),
    );
  }
}

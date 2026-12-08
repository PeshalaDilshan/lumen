import 'package:flutter/widgets.dart';

import '../../foundation/lumen_theme.dart';

/// Column configuration for [LumenTable].
class LumenTableColumn {
  const LumenTableColumn({
    required this.label,
    this.width,
    this.alignment = Alignment.centerLeft,
    this.numeric = false,
  });

  final Widget label;
  final double? width;
  final Alignment alignment;
  final bool numeric;
}

/// A lightweight data table with configurable columns and row content.
class LumenTable extends StatelessWidget {
  const LumenTable({
    required this.columns,
    required this.rows,
    this.showHeader = true,
    this.showDividers = true,
    this.alternatingRows = false,
    this.onRowTap,
    super.key,
  })  : assert(columns.length > 0),
        assert(rows.every((row) => row.length == columns.length));

  final List<LumenTableColumn> columns;
  final List<List<Widget>> rows;
  final bool showHeader;
  final bool showDividers;
  final bool alternatingRows;
  final ValueChanged<int>? onRowTap;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    final border = theme.colors.border;
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: border),
        borderRadius: BorderRadius.circular(theme.radius.md),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showHeader)
            _TableRow(
              columns: columns,
              cells: [for (final column in columns) column.label],
              header: true,
              background: theme.colors.muted,
            ),
          for (var rowIndex = 0; rowIndex < rows.length; rowIndex++) ...[
            if (showDividers || (showHeader && rowIndex == 0))
              Container(height: 1, color: border),
            _TableRow(
              columns: columns,
              cells: rows[rowIndex],
              background: alternatingRows && rowIndex.isOdd
                  ? theme.colors.muted.withOpacity(0.45)
                  : theme.colors.surface,
              onTap: onRowTap == null ? null : () => onRowTap!(rowIndex),
            ),
          ],
        ],
      ),
    );
  }
}

class _TableRow extends StatelessWidget {
  const _TableRow({
    required this.columns,
    required this.cells,
    required this.background,
    this.header = false,
    this.onTap,
  });

  final List<LumenTableColumn> columns;
  final List<Widget> cells;
  final Color background;
  final bool header;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);

    return Focus(
      canRequestFocus: onTap != null,
      onKeyEvent: (node, event) {
        if (onTap != null &&
            event is KeyDownEvent &&
            (event.logicalKey == LogicalKeyboardKey.enter ||
                event.logicalKey == LogicalKeyboardKey.space)) {
          onTap();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: Semantics(
        button: onTap != null,
        enabled: onTap != null,
        onTap: onTap,
        child: MouseRegion(
          cursor: onTap == null
              ? SystemMouseCursors.basic
              : SystemMouseCursors.click,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: ColoredBox(
              color: background,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  for (var index = 0; index < columns.length; index++)
                    _TableCell(
                      column: columns[index],
                      child: DefaultTextStyle(
                        style: header
                            ? theme.typography.label.copyWith(
                                color: theme.colors.mutedForeground,
                              )
                            : theme.typography.body.copyWith(
                                color: theme.colors.foreground,
                              ),
                        child: cells[index],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TableCell extends StatelessWidget {
  const _TableCell({required this.column, required this.child});

  final LumenTableColumn column;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    final cell = Padding(
      padding: EdgeInsets.symmetric(
        horizontal: theme.spacing.md,
        vertical: theme.spacing.sm,
      ),
      child: Align(
        alignment: column.numeric ? Alignment.centerRight : column.alignment,
        child: child,
      ),
    );
    if (column.width != null) {
      return SizedBox(width: column.width, child: cell);
    }
    return Expanded(child: cell);
  }
}

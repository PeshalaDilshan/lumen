import 'package:flutter/widgets.dart';

import '../../foundation/lumen_control_focus.dart';
import '../../foundation/lumen_theme.dart';
import '../checkbox/lumen_checkbox.dart';
import '../pagination/lumen_pagination.dart';

/// Describes a requested table sort. The application owns row ordering.
@immutable
class LumenTableSort {
  const LumenTableSort({required this.columnIndex, required this.ascending});

  final int columnIndex;
  final bool ascending;
}

/// Column configuration for [LumenTable].
class LumenTableColumn {
  const LumenTableColumn({
    required this.label,
    this.width,
    this.alignment = Alignment.centerLeft,
    this.numeric = false,
    this.sortable = false,
  }) : assert(width == null || width > 0);

  final Widget label;
  final double? width;
  final Alignment alignment;
  final bool numeric;
  final bool sortable;
}

/// A data table with controlled sorting and selection, plus optional pagination.
///
/// Sorting requests are reported through [onSort]; the application reorders
/// its source data and updates the sort indicator properties. [selectedRows]
/// contains indexes in the complete rows collection. Pagination slices the
/// supplied rows locally while [page] remains controlled by the caller.
class LumenTable extends StatelessWidget {
  const LumenTable({
    required this.columns,
    required this.rows,
    this.showHeader = true,
    this.showDividers = true,
    this.alternatingRows = false,
    this.onRowTap,
    this.sortColumnIndex,
    this.sortAscending = true,
    this.onSort,
    this.selectedRows,
    this.onSelectionChanged,
    this.page = 1,
    this.rowsPerPage,
    this.onPageChanged,
    this.maxVisiblePages = 7,
    this.showFirstLastPageButtons = false,
    super.key,
  }) : assert(columns.length > 0),
       assert(
         sortColumnIndex == null ||
             (sortColumnIndex >= 0 && sortColumnIndex < columns.length),
       ),
       assert((selectedRows == null) == (onSelectionChanged == null)),
       assert(rowsPerPage == null || rowsPerPage > 0),
       assert(rowsPerPage == null || onPageChanged != null),
       assert(page >= 1),
       assert(maxVisiblePages >= 5);

  final List<LumenTableColumn> columns;
  final List<List<Widget>> rows;
  final bool showHeader;
  final bool showDividers;
  final bool alternatingRows;
  final ValueChanged<int>? onRowTap;
  final int? sortColumnIndex;
  final bool sortAscending;
  final ValueChanged<LumenTableSort>? onSort;
  final Set<int>? selectedRows;
  final ValueChanged<Set<int>>? onSelectionChanged;
  final int page;
  final int? rowsPerPage;
  final ValueChanged<int>? onPageChanged;
  final int maxVisiblePages;
  final bool showFirstLastPageButtons;

  bool get _supportsSelection =>
      selectedRows != null && onSelectionChanged != null;

  int get _pageCount =>
      rowsPerPage == null ? 1 : (rows.length / rowsPerPage!).ceil();

  int get _effectivePage =>
      page.clamp(1, _pageCount == 0 ? 1 : _pageCount).toInt();

  List<int> get _visibleRowIndexes {
    if (rowsPerPage == null) {
      return List<int>.generate(rows.length, (index) => index);
    }
    final start = (_effectivePage - 1) * rowsPerPage!;
    final end = (start + rowsPerPage!).clamp(0, rows.length).toInt();
    return List<int>.generate(end - start, (index) => start + index);
  }

  void _requestSort(int columnIndex) {
    if (onSort == null || !columns[columnIndex].sortable) return;
    onSort!(
      LumenTableSort(
        columnIndex: columnIndex,
        ascending: sortColumnIndex == columnIndex ? !sortAscending : true,
      ),
    );
  }

  void _setRowSelected(int rowIndex, bool? selected) {
    final next = Set<int>.of(selectedRows!);
    if (selected == true) {
      next.add(rowIndex);
    } else {
      next.remove(rowIndex);
    }
    onSelectionChanged!(next);
  }

  void _setVisibleRowsSelected(bool? selected, List<int> visibleIndexes) {
    final next = Set<int>.of(selectedRows!);
    if (selected == false) {
      next.removeAll(visibleIndexes);
    } else {
      next.addAll(visibleIndexes);
    }
    onSelectionChanged!(next);
  }

  @override
  Widget build(BuildContext context) {
    assert(
      rows.every((row) => row.length == columns.length),
      'Every row must contain one cell for each column.',
    );
    final theme = LumenTheme.of(context);
    final visibleIndexes = _visibleRowIndexes;
    final selected = selectedRows ?? const <int>{};
    final allVisibleSelected =
        visibleIndexes.isNotEmpty && visibleIndexes.every(selected.contains);
    final someVisibleSelected =
        visibleIndexes.any(selected.contains) && !allVisibleSelected;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final availableWidth = constraints.hasBoundedWidth
                ? constraints.maxWidth
                : 800.0;
            final flexibleColumns = columns
                .where((column) => column.width == null)
                .length;
            final fixedWidth = columns.fold<double>(
              _supportsSelection ? 52 : 0,
              (total, column) => total + (column.width ?? 0),
            );
            final minimumWidth = fixedWidth + flexibleColumns * 160;
            final tableWidth = availableWidth > minimumWidth
                ? availableWidth
                : minimumWidth;

            return Container(
              decoration: BoxDecoration(
                border: Border.all(color: theme.colors.border),
                borderRadius: BorderRadius.circular(theme.radius.md),
              ),
              clipBehavior: Clip.antiAlias,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: tableWidth,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (showHeader)
                        _TableRow(
                          columns: columns,
                          cells: [
                            for (var index = 0; index < columns.length; index++)
                              _buildHeaderCell(context, index),
                          ],
                          leading: _supportsSelection
                              ? _buildSelectPageCheckbox(
                                  allVisibleSelected,
                                  someVisibleSelected,
                                  visibleIndexes,
                                )
                              : null,
                          header: true,
                          background: theme.colors.muted,
                        ),
                      for (final rowIndex in visibleIndexes) ...[
                        if (showDividers ||
                            (showHeader && rowIndex == visibleIndexes.first))
                          Container(height: 1, color: theme.colors.border),
                        _TableRow(
                          columns: columns,
                          cells: rows[rowIndex],
                          leading: _supportsSelection
                              ? Semantics(
                                  label: 'Select row ${rowIndex + 1}',
                                  child: LumenCheckbox(
                                    value: selected.contains(rowIndex),
                                    onChanged: (value) =>
                                        _setRowSelected(rowIndex, value),
                                  ),
                                )
                              : null,
                          selected: selected.contains(rowIndex),
                          background: selected.contains(rowIndex)
                              ? theme.colors.accent
                              : alternatingRows && rowIndex.isOdd
                              ? theme.colors.muted.withValues(alpha: 0.45)
                              : theme.colors.surface,
                          onTap: onRowTap == null
                              ? null
                              : () => onRowTap!(rowIndex),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        ),
        if (rowsPerPage != null && _pageCount > 1) ...[
          SizedBox(height: theme.spacing.md),
          LumenPagination(
            page: _effectivePage,
            pageCount: _pageCount,
            onPageChanged: onPageChanged!,
            maxVisiblePages: maxVisiblePages,
            showFirstLast: showFirstLastPageButtons,
            semanticLabel: 'Table pages',
          ),
        ],
      ],
    );
  }

  Widget _buildHeaderCell(BuildContext context, int index) {
    final column = columns[index];
    final canSort = onSort != null && column.sortable;
    final isSorted = sortColumnIndex == index;
    final theme = LumenTheme.of(context);
    final label = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(child: column.label),
        if (canSort) ...[
          SizedBox(width: theme.spacing.xs),
          Text(
            isSorted ? (sortAscending ? '↑' : '↓') : '↕',
            style: theme.typography.label.copyWith(
              color: isSorted
                  ? theme.colors.foreground
                  : theme.colors.mutedForeground,
            ),
          ),
        ],
      ],
    );

    if (!canSort) return label;
    void activate() => _requestSort(index);
    return Semantics(
      button: true,
      enabled: true,
      selected: isSorted,
      child: LumenControlFocus(
        enabled: true,
        onActivate: activate,
        borderRadius: theme.radius.xs,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: activate,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: label,
          ),
        ),
      ),
    );
  }

  Widget _buildSelectPageCheckbox(
    bool allSelected,
    bool partiallySelected,
    List<int> visibleIndexes,
  ) {
    return Semantics(
      label: 'Select all rows on this page',
      child: LumenCheckbox(
        value: allSelected
            ? true
            : partiallySelected
            ? null
            : false,
        tristate: true,
        onChanged: (value) => _setVisibleRowsSelected(value, visibleIndexes),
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
    this.leading,
    this.selected = false,
  });

  final List<LumenTableColumn> columns;
  final List<Widget> cells;
  final Color background;
  final bool header;
  final VoidCallback? onTap;
  final Widget? leading;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    final row = ColoredBox(
      color: background,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: onTap != null || leading != null ? 44 : 0,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (leading != null)
              SizedBox(width: 52, child: Center(child: leading)),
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
    );

    if (onTap == null) return row;
    return LumenControlFocus(
      enabled: true,
      onActivate: onTap,
      borderRadius: 0,
      child: Semantics(
        button: true,
        enabled: true,
        selected: selected,
        onTap: onTap,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: row,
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

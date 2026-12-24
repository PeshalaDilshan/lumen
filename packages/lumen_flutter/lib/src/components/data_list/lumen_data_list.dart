import 'package:flutter/widgets.dart';

import '../../foundation/lumen_data_state.dart';
import '../../foundation/lumen_theme.dart';
import '../spinner/lumen_spinner.dart';

/// A controlled list surface with explicit loading, empty, and error states.
class LumenDataList<T> extends StatelessWidget {
  const LumenDataList({
    required this.state,
    required this.itemBuilder,
    this.empty,
    this.loading,
    this.errorBuilder,
    this.separator,
    this.padding,
    super.key,
  });

  final LumenDataState<List<T>> state;
  final Widget Function(BuildContext context, T item, int index) itemBuilder;
  final Widget? empty;
  final Widget? loading;
  final Widget Function(BuildContext context, Object error)? errorBuilder;
  final Widget? separator;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    switch (state.status) {
      case LumenDataStatus.idle:
      case LumenDataStatus.loading:
        return loading ?? const Center(child: LumenSpinner());
      case LumenDataStatus.error:
        final error = state.error;
        return errorBuilder?.call(
              context,
              error ?? StateError('Unknown error'),
            ) ??
            Center(
              child: Text('Unable to load data', style: theme.typography.body),
            );
      case LumenDataStatus.empty:
        return empty ??
            Center(child: Text('No items', style: theme.typography.body));
      case LumenDataStatus.ready:
        final items = state.data ?? <T>[];
        if (items.isEmpty) {
          return empty ??
              Center(child: Text('No items', style: theme.typography.body));
        }
        return ListView.separated(
          padding: padding,
          itemCount: items.length,
          separatorBuilder: (_, __) => separator ?? const SizedBox.shrink(),
          itemBuilder: (context, index) =>
              itemBuilder(context, items[index], index),
        );
    }
  }
}

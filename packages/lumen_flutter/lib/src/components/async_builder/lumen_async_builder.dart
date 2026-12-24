import 'package:flutter/widgets.dart';

import '../../foundation/lumen_async.dart';
import '../alert/lumen_alert.dart';
import '../spinner/lumen_spinner.dart';

/// Builds application-owned async state with composable UI slots.
///
/// The builder never starts or retries an operation. Replace [value] when the
/// application-owned operation changes state. If a slot is omitted, idle is
/// empty, loading shows [LumenSpinner], and errors use a destructive
/// [LumenAlert].
class LumenAsyncBuilder<T> extends StatelessWidget {
  const LumenAsyncBuilder({
    required this.value,
    required this.dataBuilder,
    this.idleBuilder,
    this.loadingBuilder,
    this.errorBuilder,
    super.key,
  });

  final LumenAsyncValue<T> value;
  final WidgetBuilder? idleBuilder;
  final WidgetBuilder? loadingBuilder;
  final Widget Function(BuildContext context, T data) dataBuilder;
  final Widget Function(BuildContext context, Object error, StackTrace? trace)?
      errorBuilder;

  @override
  Widget build(BuildContext context) {
    return switch (value.status) {
      LumenAsyncStatus.idle =>
        idleBuilder?.call(context) ?? const SizedBox.shrink(),
      LumenAsyncStatus.loading => loadingBuilder?.call(context) ??
          Semantics(
            liveRegion: true,
            label: 'Loading',
            child: const Center(child: LumenSpinner()),
          ),
      LumenAsyncStatus.data => dataBuilder(context, value.data as T),
      LumenAsyncStatus.error => errorBuilder?.call(
            context,
            value.error ?? 'Unknown error',
            value.stackTrace,
          ) ??
          LumenAlert(
            variant: LumenAlertVariant.destructive,
            description: Text(value.error?.toString() ?? 'Unknown error'),
            liveRegion: true,
          ),
    };
  }
}

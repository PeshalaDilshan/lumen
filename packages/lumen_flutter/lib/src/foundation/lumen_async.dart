/// The explicit state of an asynchronous value owned by the application.
enum LumenAsyncStatus { idle, loading, data, error }

/// An immutable async state model for composing loading, data, and error UI.
///
/// This type does not run futures, retry operations, or retain listeners. The
/// application owns the operation and replaces the value as its state changes.
class LumenAsyncValue<T> {
  const LumenAsyncValue._({
    required this.status,
    this.data,
    this.error,
    this.stackTrace,
  });

  const LumenAsyncValue.idle({T? previousData})
      : this._(status: LumenAsyncStatus.idle, data: previousData);

  const LumenAsyncValue.loading({T? previousData})
      : this._(status: LumenAsyncStatus.loading, data: previousData);

  const LumenAsyncValue.data(T value)
      : this._(status: LumenAsyncStatus.data, data: value);

  const LumenAsyncValue.error(
    Object error, {
    StackTrace? stackTrace,
    T? previousData,
  }) : this._(
          status: LumenAsyncStatus.error,
          data: previousData,
          error: error,
          stackTrace: stackTrace,
        );

  final LumenAsyncStatus status;
  final T? data;
  final Object? error;
  final StackTrace? stackTrace;

  bool get isIdle => status == LumenAsyncStatus.idle;
  bool get isLoading => status == LumenAsyncStatus.loading;
  bool get hasData => status == LumenAsyncStatus.data;
  bool get hasError => status == LumenAsyncStatus.error && error != null;
}

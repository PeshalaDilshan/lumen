import 'package:flutter/foundation.dart';

/// Explicit states for data surfaces that are not necessarily futures.
enum LumenDataStatus { idle, loading, ready, empty, error }

/// Immutable data state for tables, lists, and other caller-owned surfaces.
@immutable
class LumenDataState<T> {
  const LumenDataState._({
    required this.status,
    this.data,
    this.error,
  });

  const LumenDataState.idle() : this._(status: LumenDataStatus.idle);
  const LumenDataState.loading({T? data})
      : this._(status: LumenDataStatus.loading, data: data);
  const LumenDataState.ready(T data)
      : this._(status: LumenDataStatus.ready, data: data);
  const LumenDataState.empty({T? data})
      : this._(status: LumenDataStatus.empty, data: data);
  const LumenDataState.error(Object error, {T? data})
      : this._(status: LumenDataStatus.error, data: data, error: error);

  final LumenDataStatus status;
  final T? data;
  final Object? error;
}

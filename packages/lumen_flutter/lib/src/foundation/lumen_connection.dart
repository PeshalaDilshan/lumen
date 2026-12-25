import 'dart:async';

import 'package:flutter/foundation.dart';

/// Lifecycle state of a [LumenConnection].
enum LumenConnectionState {
  disconnected,
  connecting,
  connected,
  reconnecting,
  failed,
  closing,
}

/// A transport-neutral message exchanged by application and development-tool
/// channels.
///
/// The transport adapter owns serialization. JSON-compatible payloads are
/// recommended so the same envelope can be sent over WebSocket, an in-process
/// test transport, or a development-tool bridge.
class LumenConnectionMessage {
  LumenConnectionMessage({
    required this.channel,
    required this.type,
    Map<String, Object?> payload = const <String, Object?>{},
    this.id,
    this.replyTo,
    this.target,
  }) : payload = Map.unmodifiable(payload);

  factory LumenConnectionMessage.fromJson(Map<String, Object?> json) {
    final channel = json['channel'];
    final type = json['type'];
    final payload = json['payload'];

    if (channel is! String || channel.isEmpty) {
      throw const FormatException('Connection message channel is required.');
    }
    if (type is! String || type.isEmpty) {
      throw const FormatException('Connection message type is required.');
    }
    if (payload != null && payload is! Map) {
      throw const FormatException('Connection message payload must be a map.');
    }

    return LumenConnectionMessage(
      channel: channel,
      type: type,
      payload: payload == null
          ? const <String, Object?>{}
          : Map<String, Object?>.from(payload as Map),
      id: json['id'] as String?,
      replyTo: json['replyTo'] as String?,
      target: json['target'] as String?,
    );
  }

  final String channel;
  final String type;
  final Map<String, Object?> payload;
  final String? id;
  final String? replyTo;

  /// Optional application-owned target, such as a component or view id.
  final String? target;

  Map<String, Object?> toJson() => <String, Object?>{
        'channel': channel,
        'type': type,
        if (payload.isNotEmpty) 'payload': payload,
        if (id != null) 'id': id,
        if (replyTo != null) 'replyTo': replyTo,
        if (target != null) 'target': target,
      };
}

/// A platform-specific connection implementation supplied by the application
/// or an optional tooling package.
///
/// Core deliberately does not depend on `dart:io`, browser APIs, or a
/// WebSocket package. An adapter can therefore target mobile, desktop, web,
/// or a test transport while exposing this same contract.
abstract interface class LumenConnectionTransport {
  Stream<LumenConnectionMessage> get messages;

  Future<void> connect();

  Future<void> send(LumenConnectionMessage message);

  Future<void> close();
}

/// Reconnection and request policy for [LumenConnection].
class LumenConnectionOptions {
  const LumenConnectionOptions({
    this.autoReconnect = true,
    this.maxReconnectAttempts = 3,
    this.reconnectDelay = const Duration(seconds: 1),
    this.requestTimeout = const Duration(seconds: 10),
  }) : assert(maxReconnectAttempts >= 0);

  final bool autoReconnect;
  final int maxReconnectAttempts;
  final Duration reconnectDelay;
  final Duration requestTimeout;
}

/// Coordinates one caller-owned transport for application data and
/// development-tool messages.
///
/// Components remain transport-agnostic: applications subscribe to
/// [messages] and pass resulting state back through the components' controlled
/// APIs. Use distinct channel names such as `data` and `tooling`
/// rather than allowing widgets to create their own connections.
class LumenConnection {
  LumenConnection(
    this.transport, {
    this.options = const LumenConnectionOptions(),
  });

  final LumenConnectionTransport transport;
  final LumenConnectionOptions options;

  final _messages = StreamController<LumenConnectionMessage>.broadcast();
  final _states = StreamController<LumenConnectionState>.broadcast();
  final _pending = <String, Completer<LumenConnectionMessage>>{};
  StreamSubscription<LumenConnectionMessage>? _transportSubscription;
  Timer? _reconnectTimer;
  Future<void>? _connectOperation;
  LumenConnectionState _state = LumenConnectionState.disconnected;
  var _reconnectAttempts = 0;
  var _sequence = 0;
  var _closing = false;

  LumenConnectionState get state => _state;
  Stream<LumenConnectionMessage> get messages => _messages.stream;
  Stream<LumenConnectionState> get states => _states.stream;

  Future<void> connect() {
    if (_state == LumenConnectionState.connected) return Future.value();
    return _connectOperation ??= _connect();
  }

  Future<void> _connect() async {
    _closing = false;
    _setState(
      _reconnectAttempts == 0
          ? LumenConnectionState.connecting
          : LumenConnectionState.reconnecting,
    );
    try {
      await transport.connect();
      await _transportSubscription?.cancel();
      _transportSubscription = transport.messages.listen(
        _handleMessage,
        onError: _handleTransportError,
        onDone: _handleTransportDone,
        cancelOnError: false,
      );
      _reconnectAttempts = 0;
      _setState(LumenConnectionState.connected);
    } catch (error) {
      _setState(LumenConnectionState.failed);
      _scheduleReconnect();
      rethrow;
    } finally {
      _connectOperation = null;
    }
  }

  Future<void> send(LumenConnectionMessage message) async {
    _ensureConnected();
    await transport.send(message);
  }

  /// Sends a message and waits for a message whose [replyTo] matches its id.
  Future<LumenConnectionMessage> request({
    required String channel,
    required String type,
    Map<String, Object?> payload = const <String, Object?>{},
    Duration? timeout,
  }) async {
    _ensureConnected();
    final id = _nextId();
    final completer = Completer<LumenConnectionMessage>();
    _pending[id] = completer;

    try {
      await transport.send(
        LumenConnectionMessage(
          channel: channel,
          type: type,
          payload: payload,
          id: id,
        ),
      );
      return await completer.future.timeout(timeout ?? options.requestTimeout);
    } finally {
      _pending.remove(id);
    }
  }

  Future<void> close() async {
    _closing = true;
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _setState(LumenConnectionState.closing);
    await _transportSubscription?.cancel();
    _transportSubscription = null;
    await transport.close();
    _failPending(StateError('Lumen connection closed.'));
    _setState(LumenConnectionState.disconnected);
  }

  Future<void> dispose() async {
    await close();
    await _messages.close();
    await _states.close();
  }

  void _handleMessage(LumenConnectionMessage message) {
    final replyTo = message.replyTo;
    final pending = replyTo == null ? null : _pending[replyTo];
    if (pending != null && !pending.isCompleted) {
      pending.complete(message);
    }
    if (!_messages.isClosed) _messages.add(message);
  }

  void _handleTransportError(Object error, StackTrace stackTrace) {
    if (_closing) return;
    _setState(LumenConnectionState.failed);
    _scheduleReconnect();
  }

  void _handleTransportDone() {
    if (_closing) return;
    _setState(LumenConnectionState.disconnected);
    _scheduleReconnect();
  }

  void _scheduleReconnect() {
    if (_closing ||
        !options.autoReconnect ||
        _reconnectTimer != null ||
        _reconnectAttempts >= options.maxReconnectAttempts) {
      return;
    }
    _reconnectAttempts++;
    _reconnectTimer = Timer(options.reconnectDelay, () {
      _reconnectTimer = null;
      connect().then((_) {}, onError: (_) {});
    });
  }

  void _ensureConnected() {
    if (_state != LumenConnectionState.connected) {
      throw StateError('Lumen connection is not connected.');
    }
  }

  void _failPending(Object error) {
    for (final completer in _pending.values) {
      if (!completer.isCompleted) completer.completeError(error);
    }
    _pending.clear();
  }

  String _nextId() => 'lumen-${++_sequence}';

  void _setState(LumenConnectionState next) {
    if (_state == next) return;
    _state = next;
    if (!_states.isClosed) _states.add(next);
  }
}

/// Binds one controlled application value to a [LumenConnection] channel.
///
/// The binding is deliberately separate from widgets. An application can use
/// [value] with `ValueListenableBuilder`, pass it into a component's controlled
/// API, or map it to an application-owned controller. It never opens a socket,
/// owns persistence, or changes a component's state implicitly.
class LumenConnectionBinding<T> extends ChangeNotifier
    implements ValueListenable<T?> {
  LumenConnectionBinding({
    required this.connection,
    required this.channel,
    required this.target,
    required this.decode,
    this.encode,
    this.messageType,
    T? initialValue,
    this.onDecodeError,
  }) : _value = initialValue;

  final LumenConnection connection;
  final String channel;
  final String target;
  final T Function(LumenConnectionMessage message) decode;
  final Map<String, Object?> Function(T value)? encode;
  final String? messageType;
  final void Function(Object error, StackTrace stackTrace)? onDecodeError;

  StreamSubscription<LumenConnectionMessage>? _subscription;
  T? _value;

  @override
  T? get value => _value;

  /// Starts listening to the already-owned connection.
  ///
  /// Calling this method does not connect or reconnect the transport. The
  /// application controls that lifecycle through [LumenConnection].
  void start() {
    if (_subscription != null) return;
    _subscription = connection.messages.listen(_handleMessage);
  }

  Future<void> stop() async {
    await _subscription?.cancel();
    _subscription = null;
  }

  /// Applies an application-owned value and optionally publishes it.
  Future<void> setValue(
    T next, {
    String type = 'value.changed',
    bool publish = true,
  }) async {
    _setValue(next);
    if (publish) await publishValue(next, type: type);
  }

  /// Publishes [next] without changing the local value.
  Future<void> publishValue(
    T next, {
    String type = 'value.changed',
  }) {
    final encodeValue = encode;
    if (encodeValue == null) {
      throw StateError('This binding does not have an encoder.');
    }
    return connection.send(
      LumenConnectionMessage(
        channel: channel,
        type: type,
        target: target,
        payload: encodeValue(next),
      ),
    );
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _subscription = null;
    super.dispose();
  }

  void _handleMessage(LumenConnectionMessage message) {
    if (message.channel != channel || message.target != target) return;
    if (messageType != null && message.type != messageType) return;

    try {
      _setValue(decode(message));
    } catch (error, stackTrace) {
      onDecodeError?.call(error, stackTrace);
    }
  }

  void _setValue(T next) {
    if (_value == next) return;
    _value = next;
    notifyListeners();
  }
}

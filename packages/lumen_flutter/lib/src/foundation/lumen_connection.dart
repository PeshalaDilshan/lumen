import 'dart:async';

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
    );
  }

  final String channel;
  final String type;
  final Map<String, Object?> payload;
  final String? id;
  final String? replyTo;

  Map<String, Object?> toJson() => <String, Object?>{
        'channel': channel,
        'type': type,
        if (payload.isNotEmpty) 'payload': payload,
        if (id != null) 'id': id,
        if (replyTo != null) 'replyTo': replyTo,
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

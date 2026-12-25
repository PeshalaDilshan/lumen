import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lumen_flutter/lumen_flutter.dart';

void main() {
  test('connection routes messages and request replies by id', () async {
    final transport = _TestTransport();
    final connection = LumenConnection(transport);
    final received = <LumenConnectionMessage>[];
    final subscription = connection.messages.listen(received.add);

    await connection.connect();
    expect(connection.state, LumenConnectionState.connected);

    final reply = connection.request(
      channel: 'data',
      type: 'load',
      payload: const {'resource': 'students'},
    );
    await Future<void>.delayed(Duration.zero);
    final request = transport.sent.single;
    transport.emit(
      LumenConnectionMessage(
        channel: request.channel,
        type: 'load.result',
        replyTo: request.id,
        payload: const {'count': 2},
      ),
    );

    expect((await reply).payload['count'], 2);
    await Future<void>.delayed(Duration.zero);
    expect(received.single.type, 'load.result');

    await subscription.cancel();
    await connection.dispose();
  });

  test('message envelopes validate and round-trip JSON-compatible values', () {
    final message = LumenConnectionMessage(
      channel: 'tooling',
      type: 'inspect',
      id: 'request-1',
      target: 'inspector',
      payload: const {'component': 'button'},
    );

    final decoded = LumenConnectionMessage.fromJson(message.toJson());

    expect(decoded.channel, 'tooling');
    expect(decoded.type, 'inspect');
    expect(decoded.id, 'request-1');
    expect(decoded.target, 'inspector');
    expect(decoded.payload['component'], 'button');
  });

  test('connection binding maps targeted messages and emits values', () async {
    final transport = _TestTransport();
    final connection = LumenConnection(transport);
    final binding = LumenConnectionBinding<int>(
      connection: connection,
      channel: 'data',
      target: 'counter',
      decode: (message) => message.payload['value']! as int,
      encode: (value) => {'value': value},
    );

    await connection.connect();
    binding.start();
    transport.emit(
      LumenConnectionMessage(
        channel: 'data',
        type: 'value.changed',
        target: 'counter',
        payload: const {'value': 4},
      ),
    );
    await Future<void>.delayed(Duration.zero);
    expect(binding.value, 4);

    await binding.setValue(5);
    expect(transport.sent.last.target, 'counter');
    expect(transport.sent.last.payload['value'], 5);

    await binding.stop();
    binding.dispose();
    await connection.dispose();
  });

  test('close fails pending requests and stops reconnecting', () async {
    final transport = _TestTransport();
    final connection = LumenConnection(transport);
    await connection.connect();

    final pending = connection.request(channel: 'tooling', type: 'prepare');
    await connection.close();

    await expectLater(pending, throwsStateError);
    expect(connection.state, LumenConnectionState.disconnected);
    expect(transport.closeCount, 1);
  });
}

class _TestTransport implements LumenConnectionTransport {
  final _controller = StreamController<LumenConnectionMessage>.broadcast();
  final sent = <LumenConnectionMessage>[];
  var closeCount = 0;

  @override
  Stream<LumenConnectionMessage> get messages => _controller.stream;

  @override
  Future<void> connect() async {}

  @override
  Future<void> send(LumenConnectionMessage message) async {
    sent.add(message);
  }

  @override
  Future<void> close() async {
    closeCount++;
    await _controller.close();
  }

  void emit(LumenConnectionMessage message) => _controller.add(message);
}

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumen_flutter/lumen_flutter.dart';

void main() {
  Widget themed(Widget child) {
    return LumenTheme(
      data: LumenThemeData.light(),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: child,
      ),
    );
  }

  test('async values expose explicit states without hidden work', () {
    const idle = LumenAsyncValue<int>.idle();
    const loading = LumenAsyncValue<int>.loading(previousData: 1);
    const data = LumenAsyncValue<int>.data(2);
    final error = LumenAsyncValue<int>.error(
      StateError('offline'),
      stackTrace: StackTrace.empty,
      previousData: 2,
    );

    expect(idle.isIdle, isTrue);
    expect(loading.isLoading, isTrue);
    expect(loading.data, 1);
    expect(data.hasData, isTrue);
    expect(data.data, 2);
    expect(error.hasError, isTrue);
    expect(error.data, 2);
    expect(error.stackTrace, StackTrace.empty);
  });

  testWidgets('async builder renders each state and custom slots',
      (tester) async {
    await tester.pumpWidget(
      themed(
        const LumenAsyncBuilder<String>(
          value: LumenAsyncValue.data('Ready'),
          dataBuilder: _buildData,
        ),
      ),
    );
    expect(find.text('Ready'), findsOneWidget);

    await tester.pumpWidget(
      themed(
        const LumenAsyncBuilder<String>(
          value: LumenAsyncValue.loading(),
          dataBuilder: _buildData,
        ),
      ),
    );
    expect(find.byType(LumenSpinner), findsOneWidget);

    await tester.pumpWidget(
      themed(
        LumenAsyncBuilder<String>(
          value: const LumenAsyncValue.error('Offline'),
          dataBuilder: _buildData,
          errorBuilder: (context, error, trace) => Text(error.toString()),
        ),
      ),
    );
    expect(find.text('Offline'), findsOneWidget);
  });
}

Widget _buildData(BuildContext context, String value) => Text(value);

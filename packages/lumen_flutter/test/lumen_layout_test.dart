import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumen_flutter/lumen_flutter.dart';

void main() {
  testWidgets('responsive container respects its maximum width',
      (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: SizedBox(
            width: 800,
            child: LumenResponsiveContainer(
              maxWidth: 400,
              child: SizedBox.expand(key: Key('bounded-content')),
            ),
          ),
        ),
      ),
    );

    expect(tester.getSize(find.byKey(const Key('bounded-content'))).width, 400);
  });

  testWidgets('aspect ratio uses incoming constraints', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: SizedBox(
            width: 300,
            child: LumenAspectRatio(
              aspectRatio: 2,
              child: SizedBox.expand(),
            ),
          ),
        ),
      ),
    );

    expect(tester.getSize(find.byType(LumenAspectRatio)), const Size(300, 150));
  });

  testWidgets('responsive builder classifies its incoming width',
      (tester) async {
    LumenWindowSize? size;
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.binding.setSurfaceSize(const Size(767, 600));
    await tester.pumpWidget(
      LumenTheme(
        data: LumenThemeData.light(
          breakpoints: const LumenBreakpoints(compact: 768),
        ),
        child: LumenResponsiveBuilder(
          builder: (context, value) {
            size = value;
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(size, LumenWindowSize.compact);

    await tester.binding.setSurfaceSize(const Size(768, 600));
    await tester.pumpWidget(
      LumenTheme(
        data: LumenThemeData.light(
          breakpoints: const LumenBreakpoints(compact: 768),
        ),
        child: LumenResponsiveBuilder(
          builder: (context, value) {
            size = value;
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(size, LumenWindowSize.medium);
  });
}

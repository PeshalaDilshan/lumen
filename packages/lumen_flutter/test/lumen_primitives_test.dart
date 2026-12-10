import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumen_flutter/lumen_flutter.dart';

void main() {
  Widget themed(Widget child) {
    return LumenTheme(
      data: LumenThemeData.light(),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Center(child: child),
      ),
    );
  }

  testWidgets('label marks required content', (tester) async {
    await tester.pumpWidget(themed(
      const LumenLabel(isRequired: true, child: Text('Email')),
    ),);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('*'), findsOneWidget);
  });

  testWidgets('badge renders its content', (tester) async {
    await tester.pumpWidget(themed(
      const LumenBadge(child: Text('Active')),
    ),);
    expect(find.text('Active'), findsOneWidget);
  });

  testWidgets('card invokes its tap callback', (tester) async {
    var tapped = false;
    await tester.pumpWidget(themed(
      LumenCard(onTap: () => tapped = true, child: const Text('Open')),
    ),);
    await tester.tap(find.text('Open'));
    expect(tapped, isTrue);
  });

  testWidgets('avatar renders its fallback', (tester) async {
    await tester.pumpWidget(themed(
      const LumenAvatar(child: Text('PD')),
    ),);
    expect(find.text('PD'), findsOneWidget);
  });

  testWidgets('skeleton respects its requested dimensions', (tester) async {
    await tester.pumpWidget(themed(
      const LumenSkeleton(width: 120, height: 20),
    ),);
    final size = tester.getSize(find.byType(LumenSkeleton));
    expect(size.width, 120);
    expect(size.height, 20);
  });
}

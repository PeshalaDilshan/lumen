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
    await tester.pumpWidget(
      themed(const LumenLabel(isRequired: true, child: Text('Email'))),
    );
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('*'), findsOneWidget);
  });

  testWidgets('badge renders its content', (tester) async {
    await tester.pumpWidget(themed(const LumenBadge(child: Text('Active'))));
    expect(find.text('Active'), findsOneWidget);
  });

  testWidgets('card invokes its tap callback', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      themed(LumenCard(onTap: () => tapped = true, child: const Text('Open'))),
    );
    await tester.tap(find.text('Open'));
    expect(tapped, isTrue);
  });

  testWidgets('card footer wraps actions when the card is narrow', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(
        const SizedBox(
          width: 160,
          child: LumenCard(
            padding: EdgeInsets.zero,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                LumenCardHeader(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LumenCardTitle(child: Text('Project')),
                      LumenCardDescription(child: Text('Details')),
                    ],
                  ),
                ),
                LumenCardContent(child: Text('Card body')),
                LumenCardFooter(
                  actions: [
                    LumenButton(
                      onPressed: null,
                      variant: LumenButtonVariant.outline,
                      child: Text('Cancel'),
                    ),
                    LumenButton(
                      onPressed: null,
                      child: Text('Continue'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );

    expect(find.text('Project'), findsOneWidget);
    expect(find.text('Card body'), findsOneWidget);
    expect(
      tester.getCenter(find.text('Continue')).dy,
      greaterThan(tester.getCenter(find.text('Cancel')).dy),
    );
  });

  testWidgets('item group composes and activates accessible rows', (
    tester,
  ) async {
    var activated = false;
    await tester.pumpWidget(
      themed(
        LumenItemGroup(
          children: [
            LumenItem(
              onPressed: () => activated = true,
              child: const Row(
                children: [
                  LumenItemMedia(child: Text('A')),
                  SizedBox(width: 12),
                  Expanded(
                    child: LumenItemContent(
                      children: [
                        LumenItemTitle(child: Text('Account')),
                        LumenItemDescription(
                          child: Text('Manage profile settings.'),
                        ),
                      ],
                    ),
                  ),
                  LumenItemActions(
                    children: [LumenBadge(child: Text('Active'))],
                  ),
                ],
              ),
            ),
            const LumenItemSeparator(indent: 52),
            const LumenItem(
              child: LumenItemHeader(
                children: [
                  LumenItemTitle(child: Text('Security')),
                  LumenItemFooter(
                    children: [
                      LumenItemDescription(
                        child: Text('Two-step verification'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    await tester.tap(find.text('Account'));
    expect(activated, isTrue);
    expect(find.text('Manage profile settings.'), findsOneWidget);
    expect(find.text('Two-step verification'), findsOneWidget);
  });

  testWidgets('collapsible toggles its locally owned state', (tester) async {
    await tester.pumpWidget(
      themed(
        const LumenCollapsible(
          trigger: Text('Details'),
          child: Text('Additional information'),
        ),
      ),
    );

    expect(find.text('Additional information'), findsNothing);
    await tester.tap(find.text('Details'));
    await tester.pumpAndSettle();
    expect(find.text('Additional information'), findsOneWidget);

    await tester.tap(find.text('Details'));
    await tester.pumpAndSettle();
    expect(find.text('Additional information'), findsNothing);
  });

  testWidgets(
    'collapsible reports controlled changes without mutating state',
    (tester) async {
      bool? requestedExpansion;
      await tester.pumpWidget(
        themed(
          LumenCollapsible(
            trigger: const Text('More'),
            expanded: false,
            onChanged: (value) => requestedExpansion = value,
            child: const Text('Controlled content'),
          ),
        ),
      );

      await tester.tap(find.text('More'));
      await tester.pumpAndSettle();

      expect(requestedExpansion, isTrue);
      expect(find.text('Controlled content'), findsNothing);
    },
  );

  testWidgets('avatar renders its fallback', (tester) async {
    await tester.pumpWidget(themed(const LumenAvatar(child: Text('PD'))));
    expect(find.text('PD'), findsOneWidget);
  });

  testWidgets('skeleton respects its requested dimensions', (tester) async {
    await tester.pumpWidget(
      themed(const LumenSkeleton(width: 120, height: 20)),
    );
    final size = tester.getSize(find.byType(LumenSkeleton));
    expect(size.width, 120);
    expect(size.height, 20);
  });
}

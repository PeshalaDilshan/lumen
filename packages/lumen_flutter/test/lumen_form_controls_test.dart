import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumen_flutter/lumen_flutter.dart';

void main() {
  Widget themed(Widget child) => LumenApp(
        theme: LumenThemeData.light(),
        home: Center(child: child),
      );

  testWidgets('text field reports edits', (tester) async {
    final controller = TextEditingController();
    var changed = '';
    await tester.pumpWidget(
      themed(
        LumenTextField(controller: controller, onChanged: (v) => changed = v),
      ),
    );
    await tester.enterText(find.byType(EditableText), 'Lumen');
    expect(changed, 'Lumen');
    expect(controller.text, 'Lumen');
  });

  testWidgets('structured validation is shown by fields', (tester) async {
    const message = 'Enter a project name';
    await tester.pumpWidget(
      themed(
        const Column(
          children: [
            LumenField(
              label: Text('Project'),
              validation: LumenValidationResult.invalid(message),
              child: SizedBox(),
            ),
            LumenTextField(
              label: 'Project',
              validation: LumenValidationResult.invalid(message),
            ),
          ],
        ),
      ),
    );

    expect(find.text(message), findsNWidgets(2));
  });

  testWidgets('number field reports parsed values and range failures', (
    tester,
  ) async {
    final values = <double?>[];
    await tester.pumpWidget(
      themed(
        LumenNumberField(
          label: 'Amount',
          min: 1,
          max: 10,
          onChanged: values.add,
        ),
      ),
    );

    await tester.enterText(find.byType(EditableText), '4.5');
    await tester.enterText(find.byType(EditableText), '12');
    await tester.enterText(find.byType(EditableText), 'bad');

    expect(values, [4.5, null, null]);
  });

  testWidgets('date field reports ISO dates and range failures',
      (tester) async {
    final values = <DateTime?>[];
    await tester.pumpWidget(
      themed(
        LumenDateField(
          label: 'Due date',
          min: DateTime(2026, 1, 1),
          max: DateTime(2026, 12, 31),
          onChanged: values.add,
        ),
      ),
    );

    await tester.enterText(find.byType(EditableText), '2026-06-14');
    await tester.enterText(find.byType(EditableText), '2027-01-01');
    await tester.enterText(find.byType(EditableText), 'not-a-date');

    expect(values, [DateTime(2026, 6, 14), null, null]);
  });

  testWidgets('formatted fields parse values without rewriting input',
      (tester) async {
    final currency = <double?>[];
    final times = <LumenTimeValue?>[];
    final dateTimes = <DateTime?>[];
    await tester.pumpWidget(
      themed(
        Column(
          children: [
            LumenCurrencyField(onChanged: currency.add),
            LumenTimeField(onChanged: times.add),
            LumenDateTimeField(onChanged: dateTimes.add),
          ],
        ),
      ),
    );

    final fields = find.byType(EditableText);
    await tester.enterText(fields.at(0), '12.50');
    await tester.enterText(fields.at(1), '09:45');
    await tester.enterText(fields.at(1), '25:00');
    await tester.enterText(fields.at(2), '2026-12-25 18:30');

    expect(currency, [12.5]);
    expect(times, [const LumenTimeValue(hour: 9, minute: 45), null]);
    expect(dateTimes, [DateTime(2026, 12, 25, 18, 30)]);
  });

  testWidgets('phone field normalizes callback values while preserving text',
      (tester) async {
    final values = <String>[];
    final controller = TextEditingController();
    await tester.pumpWidget(
      themed(LumenPhoneField(controller: controller, onChanged: values.add)),
    );

    await tester.enterText(find.byType(EditableText), '+94 (77) 123-4567');

    expect(values, ['+94771234567']);
    expect(controller.text, '+94 (77) 123-4567');
  });

  test('form controller keeps immutable field results and submission state',
      () {
    final controller = LumenFormController();
    controller.setSubmitting(true);
    controller.setResult(
      'email',
      const LumenValidationResult.invalid('Invalid email'),
    );

    expect(controller.isSubmitting, isTrue);
    expect(controller.results['email']?.message, 'Invalid email');
    expect(
      () => controller.results['email'] = const LumenValidationResult.valid(),
      throwsUnsupportedError,
    );

    controller.clearResult('email');
    expect(controller.results, isEmpty);
    controller.dispose();
  });

  testWidgets('form controller owns validation, save, and reset state', (
    tester,
  ) async {
    final controller = LumenFormController();
    var saved = false;
    await tester.pumpWidget(
      themed(
        LumenForm(
          controller: controller,
          child: FormField<String>(
            initialValue: 'draft',
            validator: (value) => value == 'draft' ? 'Still a draft' : null,
            onSaved: (_) => saved = true,
            builder: (state) => Text(state.value ?? ''),
          ),
        ),
      ),
    );

    expect(controller.validate(), isFalse);
    controller.save();
    expect(saved, isTrue);
    controller.reset();
    expect(find.text('draft'), findsOneWidget);
    controller.dispose();
  });

  test('data state exposes status, data, and error without hidden work', () {
    const ready = LumenDataState<String>.ready('loaded');
    const failure = LumenDataState<String>.error('offline');

    expect(ready.status, LumenDataStatus.ready);
    expect(ready.data, 'loaded');
    expect(failure.status, LumenDataStatus.error);
    expect(failure.error, 'offline');
  });

  testWidgets('explicit field errors take precedence over validation', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(
        const LumenField(
          label: Text('Project'),
          error: Text('Use a unique name'),
          validation: LumenValidationResult.invalid('Required'),
          child: SizedBox(),
        ),
      ),
    );

    expect(find.text('Use a unique name'), findsOneWidget);
    expect(find.text('Required'), findsNothing);
  });

  testWidgets('checkbox toggles its value', (tester) async {
    var value = false;
    await tester.pumpWidget(
      themed(LumenCheckbox(value: value, onChanged: (v) => value = v ?? false)),
    );
    await tester.tap(find.byType(LumenCheckbox));
    expect(value, isTrue);
  });

  testWidgets('switch toggles its value', (tester) async {
    var value = false;
    await tester.pumpWidget(
      themed(LumenSwitch(value: value, onChanged: (v) => value = v)),
    );
    await tester.tap(find.byType(LumenSwitch));
    expect(value, isTrue);
  });

  testWidgets('radio reports selection', (tester) async {
    String? selected;
    await tester.pumpWidget(
      themed(
        LumenRadio<String>(
          value: 'one',
          groupValue: null,
          onChanged: (v) => selected = v,
        ),
      ),
    );
    await tester.tap(find.byType(LumenRadio<String>));
    expect(selected, 'one');
  });
}

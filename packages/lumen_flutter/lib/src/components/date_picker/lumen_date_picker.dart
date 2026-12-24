import 'package:flutter/widgets.dart';

import '../button/lumen_button.dart';
import '../calendar/lumen_calendar.dart';
import '../dialog/lumen_dialog.dart';

/// A controlled date selector that presents [LumenCalendar] in a modal dialog.
class LumenDatePicker extends StatelessWidget {
  const LumenDatePicker({
    required this.selectedDate,
    required this.onChanged,
    this.initialDate,
    this.minimumDate,
    this.maximumDate,
    this.isDateEnabled,
    this.semanticLabel = 'Choose date',
    this.dateLabelBuilder,
    super.key,
  });

  final DateTime? selectedDate;
  final ValueChanged<DateTime> onChanged;
  final DateTime? initialDate;
  final DateTime? minimumDate;
  final DateTime? maximumDate;
  final bool Function(DateTime date)? isDateEnabled;
  final String semanticLabel;
  final String Function(DateTime? date)? dateLabelBuilder;

  String _dateLabel() {
    final customLabel = dateLabelBuilder?.call(selectedDate);
    if (customLabel != null) return customLabel;
    return selectedDate?.toIso8601String().split('T').first ?? semanticLabel;
  }

  @override
  Widget build(BuildContext context) {
    final valueLabel = _dateLabel();
    return Semantics(
      label: semanticLabel,
      value: selectedDate == null ? null : valueLabel,
      child: LumenButton(
        onPressed: () {
          LumenDialog.show<DateTime>(
            context: context,
            builder: (dialogContext) => LumenDialog(
              title: Text(semanticLabel),
              semanticLabel: semanticLabel,
              content: LumenCalendar(
                selectedDate: selectedDate,
                initialDate: initialDate,
                isControlled: true,
                minimumDate: minimumDate,
                maximumDate: maximumDate,
                isDateEnabled: isDateEnabled,
                onChanged: (date) {
                  onChanged(date);
                  Navigator.of(dialogContext).pop(date);
                },
              ),
            ),
          );
        },
        variant: LumenButtonVariant.outline,
        child: Text(valueLabel),
      ),
    );
  }
}

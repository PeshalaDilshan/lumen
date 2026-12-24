import 'package:flutter/widgets.dart';

import '../../foundation/lumen_control_focus.dart';
import '../../foundation/lumen_theme.dart';

/// A month-based calendar for selecting a single date.
class LumenCalendar extends StatefulWidget {
  const LumenCalendar({
    this.selectedDate,
    this.initialDate,
    this.isControlled = false,
    this.minimumDate,
    this.maximumDate,
    this.firstDayOfWeek = DateTime.monday,
    this.onChanged,
    this.isDateEnabled,
    super.key,
  }) : assert(
         firstDayOfWeek >= DateTime.monday && firstDayOfWeek <= DateTime.sunday,
       );

  final DateTime? selectedDate;
  final DateTime? initialDate;
  final bool isControlled;
  final DateTime? minimumDate;
  final DateTime? maximumDate;
  final int firstDayOfWeek;
  final ValueChanged<DateTime>? onChanged;
  final bool Function(DateTime date)? isDateEnabled;

  @override
  State<LumenCalendar> createState() => _LumenCalendarState();
}

class _LumenCalendarState extends State<LumenCalendar> {
  late DateTime _visibleMonth;
  DateTime? _internalSelected;

  DateTime get _today {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  bool get _isControlled =>
      widget.isControlled ||
      widget.selectedDate != null ||
      widget.onChanged != null;

  DateTime? get _selected =>
      _isControlled ? widget.selectedDate : _internalSelected;

  @override
  void initState() {
    super.initState();
    final initial = widget.selectedDate ?? widget.initialDate ?? _today;
    _internalSelected = widget.initialDate;
    _visibleMonth = DateTime(initial.year, initial.month);
  }

  @override
  void didUpdateWidget(covariant LumenCalendar oldWidget) {
    super.didUpdateWidget(oldWidget);
    final wasControlled =
        oldWidget.isControlled ||
        oldWidget.selectedDate != null ||
        oldWidget.onChanged != null;
    if (wasControlled && !_isControlled) {
      _internalSelected = oldWidget.selectedDate;
    }

    if (widget.selectedDate != oldWidget.selectedDate &&
        widget.selectedDate != null) {
      final selected = widget.selectedDate!;
      _visibleMonth = DateTime(selected.year, selected.month);
    }
  }

  DateTime _dateOnly(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  bool _isEnabled(DateTime date) {
    final day = _dateOnly(date);
    if (widget.minimumDate != null &&
        day.isBefore(_dateOnly(widget.minimumDate!))) {
      return false;
    }
    if (widget.maximumDate != null &&
        day.isAfter(_dateOnly(widget.maximumDate!))) {
      return false;
    }
    return widget.isDateEnabled?.call(day) ?? true;
  }

  void _changeMonth(int amount) {
    setState(() {
      _visibleMonth = DateTime(
        _visibleMonth.year,
        _visibleMonth.month + amount,
      );
    });
  }

  void _select(DateTime date) {
    if (!_isEnabled(date)) return;
    final selected = _dateOnly(date);
    if (_isControlled) {
      widget.onChanged!(selected);
    } else {
      setState(() => _internalSelected = selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    final monthStart = DateTime(_visibleMonth.year, _visibleMonth.month);
    final leading = (monthStart.weekday - widget.firstDayOfWeek + 7) % 7;
    final daysInMonth = DateTime(
      _visibleMonth.year,
      _visibleMonth.month + 1,
      0,
    ).day;
    final cellCount = ((leading + daysInMonth + 6) ~/ 7) * 7;
    final weekdayLabels = [
      for (var i = 0; i < 7; i++)
        _weekdayLabel((widget.firstDayOfWeek - 1 + i) % 7),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth;
        final calendarWidth = availableWidth.isFinite
            ? availableWidth.clamp(344.0, 360.0).toDouble()
            : 360.0;
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: calendarWidth,
            child: Container(
              width: double.infinity,
              constraints: const BoxConstraints(maxWidth: 360),
              padding: EdgeInsets.all(theme.spacing.md),
              decoration: BoxDecoration(
                color: theme.colors.surface,
                border: Border.all(color: theme.colors.border),
                borderRadius: BorderRadius.circular(theme.radius.lg),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: DefaultTextStyle(
                          style: theme.typography.title.copyWith(
                            color: theme.colors.foreground,
                          ),
                          child: Text(_monthLabel(_visibleMonth)),
                        ),
                      ),
                      _CalendarNavButton(
                        symbol: '‹',
                        label: 'Previous month',
                        onPressed: () => _changeMonth(-1),
                      ),
                      _CalendarNavButton(
                        symbol: '›',
                        label: 'Next month',
                        onPressed: () => _changeMonth(1),
                      ),
                    ],
                  ),
                  SizedBox(height: theme.spacing.md),
                  Row(
                    children: [
                      for (final label in weekdayLabels)
                        Expanded(
                          child: Center(
                            child: Text(
                              label,
                              style: theme.typography.label.copyWith(
                                color: theme.colors.mutedForeground,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  SizedBox(height: theme.spacing.xs),
                  for (var row = 0; row < cellCount ~/ 7; row++)
                    Row(
                      children: [
                        for (var column = 0; column < 7; column++)
                          Builder(
                            builder: (context) {
                              final date = DateTime(
                                _visibleMonth.year,
                                _visibleMonth.month,
                                row * 7 + column - leading + 1,
                              );
                              return Expanded(
                                child: _CalendarDay(
                                  date: date,
                                  inVisibleMonth:
                                      date.month == _visibleMonth.month,
                                  selected:
                                      _selected != null &&
                                      _dateOnly(_selected!) == _dateOnly(date),
                                  today: _today == _dateOnly(date),
                                  enabled: _isEnabled(date),
                                  onPressed: _select,
                                ),
                              );
                            },
                          ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  String _weekdayLabel(int index) =>
      const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][index];

  String _monthLabel(DateTime date) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${months[date.month - 1]} ${date.year}';
  }
}

class _CalendarNavButton extends StatelessWidget {
  const _CalendarNavButton({
    required this.symbol,
    required this.label,
    required this.onPressed,
  });

  final String symbol;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    return LumenControlFocus(
      enabled: true,
      onActivate: onPressed,
      borderRadius: theme.radius.sm,
      child: Semantics(
        button: true,
        label: label,
        onTap: onPressed,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onPressed,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
            child: Center(
              child: Text(
                symbol,
                style: theme.typography.title.copyWith(
                  color: theme.colors.foreground,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CalendarDay extends StatelessWidget {
  const _CalendarDay({
    required this.date,
    required this.inVisibleMonth,
    required this.selected,
    required this.today,
    required this.enabled,
    required this.onPressed,
  });

  final DateTime date;
  final bool inVisibleMonth;
  final bool selected;
  final bool today;
  final bool enabled;
  final ValueChanged<DateTime> onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = LumenTheme.of(context);
    final foreground = !enabled
        ? theme.colors.mutedForeground.withValues(alpha: 0.4)
        : selected
        ? theme.colors.primaryForeground
        : inVisibleMonth
        ? theme.colors.foreground
        : theme.colors.mutedForeground;
    const weekdays = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    final dateLabel =
        '${weekdays[date.weekday - 1]}, ${months[date.month - 1]} ${date.day}, ${date.year}';

    return LumenControlFocus(
      enabled: enabled,
      onActivate: enabled ? () => onPressed(date) : null,
      borderRadius: theme.radius.md,
      child: Semantics(
        button: true,
        selected: selected,
        enabled: enabled,
        label: dateLabel,
        hint: today ? 'Today' : null,
        onTap: enabled ? () => onPressed(date) : null,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: enabled ? () => onPressed(date) : null,
          child: Container(
            height: 44,
            margin: const EdgeInsets.all(1),
            decoration: BoxDecoration(
              color: selected ? theme.colors.primary : const Color(0x00000000),
              borderRadius: BorderRadius.circular(theme.radius.md),
              border: today && !selected
                  ? Border.all(color: theme.colors.primary)
                  : null,
            ),
            alignment: Alignment.center,
            child: Text(
              '${date.day}',
              style: theme.typography.label.copyWith(color: foreground),
            ),
          ),
        ),
      ),
    );
  }
}

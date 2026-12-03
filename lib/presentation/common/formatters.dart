import 'package:intl/intl.dart';

import '../../core/utils/date_x.dart';
import '../../domain/models/task.dart';
import '../../l10n/app_localizations.dart';

/// Locale-independent numeric formats (no month names required).
class Fmt {
  const Fmt._();

  static final DateFormat _dayMonth = DateFormat('dd/MM');
  static final DateFormat _fullDate = DateFormat('dd/MM/yyyy');
  static final DateFormat _time = DateFormat('HH:mm');
  static final DateFormat _dateTime = DateFormat('dd/MM/yyyy HH:mm');
  static final DateFormat _weekday = DateFormat('EEE');

  static String dayMonth(DateTime value) => _dayMonth.format(value);

  static String fullDate(DateTime value) => _fullDate.format(value);

  static String time(DateTime value) => _time.format(value);

  static String dateTime(DateTime value) => _dateTime.format(value);

  static String weekday(DateTime value) => _weekday.format(value);

  /// Human label for a due date: "Today", "Tomorrow", "12/03"...
  static String dueLabel(DateTime due, AppLocalizations l10n, {DateTime? now}) {
    final today = dateOnly(now ?? DateTime.now());
    final target = dateOnly(due);
    final diff = target.difference(today).inDays;
    return switch (diff) {
      0 => l10n.today,
      1 => l10n.tomorrow,
      -1 => '${l10n.overdue} · ${_dayMonth.format(due)}',
      _ => _dayMonth.format(due),
    };
  }

  static String duration(int minutes, AppLocalizations l10n) {
    final parts = splitMinutes(minutes);
    if (parts.hours == 0) return l10n.minuteValue(parts.minutes);
    return l10n.hourMinuteValue(parts.hours, parts.minutes);
  }

  /// Keeps one decimal when the value is not a whole number (e.g. 62.5%).
  static String percent(double value) {
    final rounded = value.roundToDouble();
    if ((value - rounded).abs() < 0.05) return '${rounded.toInt()}%';
    return '${value.toStringAsFixed(1)}%';
  }

  /// Greeting bucket: 0 morning, 1 afternoon, 2 evening.
  static int greetingBucket(DateTime now) {
    if (now.hour < 12) return 0;
    if (now.hour < 18) return 1;
    return 2;
  }
}

extension TaskDueLabel on Task {
  String dueLabel(AppLocalizations l10n, {DateTime? now}) =>
      Fmt.dueLabel(dueDate, l10n, now: now);
}

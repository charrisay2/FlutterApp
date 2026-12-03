/// Small, dependency-free date helpers.
///
/// They are intentionally pure functions so they can be unit tested without
/// spinning up a Flutter widget tree.
library;

DateTime dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// Monday-based start of week.
DateTime startOfWeek(DateTime value) {
  final day = dateOnly(value);
  return day.subtract(Duration(days: day.weekday - 1));
}

/// Monday-based start of the ISO week, used by the analytics charts.
DateTime startOfDay(DateTime value) => dateOnly(value);

int daysBetween(DateTime from, DateTime to) =>
    dateOnly(to).difference(dateOnly(from)).inDays;

/// Returns the next occurrence of a recurring task deadline.
DateTime nextOccurrence(DateTime from, int everyDays) =>
    dateOnly(from).add(Duration(days: everyDays));

/// Formats a duration as `2h 30m` style components.
({int hours, int minutes}) splitMinutes(int totalMinutes) {
  final safe = totalMinutes < 0 ? 0 : totalMinutes;
  return (hours: safe ~/ 60, minutes: safe % 60);
}

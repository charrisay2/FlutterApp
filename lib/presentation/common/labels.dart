import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/models/enums.dart';
import '../../l10n/app_localizations.dart';

extension TaskPriorityX on TaskPriority {
  String label(AppLocalizations l10n) => switch (this) {
    TaskPriority.low => l10n.priorityLow,
    TaskPriority.medium => l10n.priorityMedium,
    TaskPriority.high => l10n.priorityHigh,
  };

  Color get color => switch (this) {
    TaskPriority.low => const Color(0xFF0984E3),
    TaskPriority.medium => const Color(0xFFF0A500),
    TaskPriority.high => AppTheme.danger,
  };

  IconData get icon => switch (this) {
    TaskPriority.low => Icons.flag_outlined,
    TaskPriority.medium => Icons.flag,
    TaskPriority.high => Icons.local_fire_department,
  };
}

extension TaskStatusX on TaskStatus {
  String label(AppLocalizations l10n) => switch (this) {
    TaskStatus.todo => l10n.statusTodo,
    TaskStatus.inProgress => l10n.statusInProgress,
    TaskStatus.review => l10n.statusReview,
    TaskStatus.done => l10n.statusDone,
  };

  Color get color => switch (this) {
    TaskStatus.todo => const Color(0xFF636E72),
    TaskStatus.inProgress => const Color(0xFF0984E3),
    TaskStatus.review => const Color(0xFFE17055),
    TaskStatus.done => AppTheme.accent,
  };

  IconData get icon => switch (this) {
    TaskStatus.todo => Icons.radio_button_unchecked,
    TaskStatus.inProgress => Icons.timelapse,
    TaskStatus.review => Icons.visibility_outlined,
    TaskStatus.done => Icons.check_circle,
  };
}

extension RecurrenceTypeX on RecurrenceType {
  String label(AppLocalizations l10n) => switch (this) {
    RecurrenceType.none => l10n.recurrenceNone,
    RecurrenceType.daily => l10n.recurrenceDaily,
    RecurrenceType.weekly => l10n.recurrenceWeekly,
    RecurrenceType.monthly => l10n.recurrenceMonthly,
  };
}

extension TaskFilterX on TaskFilter {
  String label(AppLocalizations l10n) => switch (this) {
    TaskFilter.all => l10n.all,
    TaskFilter.today => l10n.filterToday,
    TaskFilter.tomorrow => l10n.filterTomorrow,
    TaskFilter.upcoming => l10n.filterUpcoming,
    TaskFilter.overdue => l10n.filterOverdue,
    TaskFilter.completed => l10n.filterCompleted,
  };
}

extension FocusSessionTypeX on FocusSessionType {
  String label(AppLocalizations l10n) => switch (this) {
    FocusSessionType.focus => l10n.focusMode,
    FocusSessionType.shortBreak => l10n.shortBreak,
    FocusSessionType.longBreak => l10n.longBreak,
  };

  Color get color => switch (this) {
    FocusSessionType.focus => AppTheme.seed,
    FocusSessionType.shortBreak => AppTheme.accent,
    FocusSessionType.longBreak => const Color(0xFF0984E3),
  };
}

extension AppNotificationTypeX on AppNotificationType {
  String label(AppLocalizations l10n) => switch (this) {
    AppNotificationType.deadline => l10n.notifDeadlineTitle,
    AppNotificationType.overdue => l10n.notifOverdueTitle,
    AppNotificationType.pomodoro => l10n.notifPomodoroTitle,
    AppNotificationType.system => l10n.appName,
  };

  IconData get icon => switch (this) {
    AppNotificationType.deadline => Icons.schedule,
    AppNotificationType.overdue => Icons.warning_amber_rounded,
    AppNotificationType.pomodoro => Icons.timer_outlined,
    AppNotificationType.system => Icons.info_outline,
  };

  Color get color => switch (this) {
    AppNotificationType.deadline => const Color(0xFFF0A500),
    AppNotificationType.overdue => AppTheme.danger,
    AppNotificationType.pomodoro => AppTheme.seed,
    AppNotificationType.system => const Color(0xFF0984E3),
  };
}

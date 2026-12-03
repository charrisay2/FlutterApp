import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:table_calendar/table_calendar.dart' hide isSameDay;

import '../../core/theme/app_theme.dart';
import '../../core/utils/date_x.dart';
import '../../domain/models/task.dart';
import '../../l10n/app_localizations.dart';
import '../common/formatters.dart';
import '../common/widgets.dart';
import '../settings/settings_view_model.dart';
import '../tasks/task_editor_sheet.dart';
import '../tasks/tasks_view_model.dart';

class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = dateOnly(DateTime.now());
  CalendarFormat _format = CalendarFormat.month;

  List<Task> _tasksFor(DateTime day, List<Task> all) =>
      all.where((t) => isSameDay(t.dueDate, day)).toList()
        ..sort((a, b) => a.dueDate.compareTo(b.dueDate));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = ref.watch(localeCodeProvider);
    final all = ref.watch(tasksViewModelProvider).all;
    final dayTasks = _tasksFor(_selectedDay, all);
    final notifier = ref.read(tasksViewModelProvider.notifier);

    final calendar = Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
        child: TableCalendar<Task>(
          locale: locale,
          firstDay: DateTime(2020),
          lastDay: DateTime(2100),
          focusedDay: _focusedDay,
          calendarFormat: _format,
          startingDayOfWeek: StartingDayOfWeek.monday,
          availableCalendarFormats: {
            CalendarFormat.month: l10n.calendarMonth,
            CalendarFormat.twoWeeks: l10n.calendarWeek,
            CalendarFormat.week: l10n.calendarWeek,
          },
          selectedDayPredicate: (day) => isSameDay(day, _selectedDay),
          eventLoader: (day) => _tasksFor(day, all),
          onDaySelected: (selected, focused) {
            setState(() {
              _selectedDay = dateOnly(selected);
              _focusedDay = focused;
            });
          },
          onFormatChanged: (format) => setState(() => _format = format),
          onPageChanged: (focused) => _focusedDay = focused,
          calendarStyle: CalendarStyle(
            outsideDaysVisible: false,
            todayDecoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.18),
              shape: BoxShape.circle,
            ),
            todayTextStyle: TextStyle(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w700,
            ),
            selectedDecoration: BoxDecoration(
              color: theme.colorScheme.primary,
              shape: BoxShape.circle,
            ),
            markerDecoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.65),
              shape: BoxShape.circle,
            ),
            markersMaxCount: 3,
            markerSize: 5,
            markerMargin: const EdgeInsets.symmetric(horizontal: 1.4),
          ),
          headerStyle: HeaderStyle(
            formatButtonShowsNext: false,
            titleCentered: false,
            formatButtonDecoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: theme.colorScheme.outlineVariant),
            ),
            formatButtonTextStyle:
                theme.textTheme.labelSmall ?? const TextStyle(),
            leftChevronIcon: const Icon(Icons.chevron_left, size: 20),
            rightChevronIcon: const Icon(Icons.chevron_right, size: 20),
          ),
          daysOfWeekStyle: DaysOfWeekStyle(
            weekdayStyle: (theme.textTheme.labelSmall ?? const TextStyle())
                .copyWith(color: theme.colorScheme.onSurfaceVariant),
            weekendStyle: (theme.textTheme.labelSmall ?? const TextStyle())
                .copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ),
      ),
    );

    final dayPanel = Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionHeader(
              title: Fmt.fullDate(_selectedDay),
              action: IconButton.filledTonal(
                tooltip: l10n.addTaskForDay,
                onPressed: () =>
                    showTaskEditor(context, initialDate: _selectedDay),
                icon: const Icon(Icons.add, size: 18),
              ),
            ),
            if (dayTasks.isEmpty)
              EmptyState(
                icon: Icons.event_available,
                title: l10n.noTasksThisDay,
                action: TextButton.icon(
                  onPressed: () =>
                      showTaskEditor(context, initialDate: _selectedDay),
                  icon: const Icon(Icons.add, size: 16),
                  label: Text(l10n.addTaskForDay),
                ),
              )
            else
              for (var i = 0; i < dayTasks.length; i++) ...[
                TaskTile(
                  task: dayTasks[i],
                  onToggle: () => notifier.toggleDone(dayTasks[i]),
                  onTap: () => showTaskEditor(context, task: dayTasks[i]),
                ),
                if (i != dayTasks.length - 1) const Divider(),
              ],
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.circle, size: 8, color: AppTheme.danger),
                const SizedBox(width: 6),
                Text(
                  l10n.overdue,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 14),
                Icon(Icons.circle, size: 8, color: theme.colorScheme.primary),
                const SizedBox(width: 6),
                Text(
                  l10n.today,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 980;
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1180),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppPageHeader(
                    title: l10n.calendarTitle,
                    subtitle: l10n.taskCountLabel(dayTasks.length),
                  ),
                  const SizedBox(height: 16),
                  if (wide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 3, child: calendar),
                        const SizedBox(width: 16),
                        Expanded(flex: 2, child: dayPanel),
                      ],
                    )
                  else ...[
                    calendar,
                    const SizedBox(height: 16),
                    dayPanel,
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

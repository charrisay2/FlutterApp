import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/date_x.dart';
import '../../domain/models/enums.dart';
import '../../domain/models/task.dart';
import '../../l10n/app_localizations.dart';
import '../common/formatters.dart';
import '../common/labels.dart';
import '../common/widgets.dart';
import '../focus/focus_view_model.dart';
import '../tasks/tasks_view_model.dart';

class PomodoroScreen extends ConsumerWidget {
  const PomodoroScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final state = ref.watch(focusViewModelProvider);
    final notifier = ref.read(focusViewModelProvider.notifier);
    final tasks = ref.watch(tasksViewModelProvider).all;
    final openTasks = tasks.where((t) => !t.isDone).toList();

    final todaySessions = state.sessions
        .where(
          (s) =>
              s.type == FocusSessionType.focus &&
              isSameDay(s.startedAt, DateTime.now()),
        )
        .toList();
    final todayMinutes = todaySessions.fold<int>(
      0,
      (sum, s) => sum + s.durationMinutes,
    );

    final timer = Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final mode in FocusSessionType.values)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: Text(mode.label(l10n)),
                      selected: state.mode == mode,
                      onSelected: (_) => notifier.setMode(mode),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: 240,
              height: 240,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 240,
                    height: 240,
                    child: CircularProgressIndicator(
                      value: state.progress.clamp(0.0, 1.0),
                      strokeWidth: 14,
                      strokeCap: StrokeCap.round,
                      backgroundColor: state.mode.color.withValues(alpha: 0.12),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        state.mode.color,
                      ),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        state.clock,
                        style: theme.textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        state.mode.label(l10n),
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: state.mode.color,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                OutlinedButton.icon(
                  onPressed: notifier.reset,
                  icon: const Icon(Icons.refresh, size: 18),
                  label: Text(l10n.reset),
                ),
                const SizedBox(width: 10),
                FilledButton.icon(
                  onPressed: notifier.toggle,
                  style: FilledButton.styleFrom(
                    backgroundColor: state.mode.color,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 26,
                      vertical: 16,
                    ),
                  ),
                  icon: Icon(
                    state.running ? Icons.pause : Icons.play_arrow,
                    size: 20,
                  ),
                  label: Text(state.running ? l10n.pause : l10n.start),
                ),
                const SizedBox(width: 10),
                IconButton.filledTonal(
                  tooltip: l10n.skip,
                  onPressed: notifier.skip,
                  icon: const Icon(Icons.skip_next),
                ),
              ],
            ),
            const SizedBox(height: 22),
            const Divider(),
            const SizedBox(height: 14),
            Row(
              children: [
                Icon(
                  Icons.task_alt,
                  size: 16,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Text(
                  l10n.selectTask,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: theme.inputDecorationTheme.fillColor,
                borderRadius: BorderRadius.circular(14),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: openTasks.any((t) => t.id == state.taskId)
                      ? state.taskId!
                      : '',
                  isExpanded: true,
                  borderRadius: BorderRadius.circular(14),
                  items: [
                    DropdownMenuItem(
                      value: '',
                      child: Text(l10n.noTaskSelected),
                    ),
                    for (final Task task in openTasks)
                      DropdownMenuItem(
                        value: task.id,
                        child: Text(
                          task.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (value) {
                    if (value == null || value.isEmpty) {
                      notifier.selectTask(null);
                      return;
                    }
                    for (final task in openTasks) {
                      if (task.id == value) {
                        notifier.selectTask(task);
                        break;
                      }
                    }
                  },
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              l10n.pomodoroHint,
              textAlign: TextAlign.center,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );

    final stats = Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionHeader(title: l10n.todayFocus),
            Row(
              children: [
                Expanded(
                  child: _FocusStat(
                    value: Fmt.duration(todayMinutes, l10n),
                    label: l10n.statFocusTime,
                    color: AppTheme.accent,
                    icon: Icons.timer_outlined,
                  ),
                ),
                Expanded(
                  child: _FocusStat(
                    value: '${todaySessions.length}',
                    label: l10n.sessionsCount(todaySessions.length),
                    color: AppTheme.seed,
                    icon: Icons.local_fire_department_outlined,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            SectionHeader(title: l10n.focusHistory),
            if (state.sessions.isEmpty)
              EmptyState(
                icon: Icons.hourglass_empty,
                title: l10n.noData,
                message: l10n.pomodoroHint,
              )
            else
              for (final session in state.sessions.take(6))
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: AppTheme.accent.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.check,
                          size: 16,
                          color: AppTheme.accent,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              session.taskTitle ?? l10n.focusMode,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              '${Fmt.dayMonth(session.startedAt)} · ${Fmt.time(session.startedAt)}',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        l10n.minuteValue(session.durationMinutes),
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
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
              constraints: const BoxConstraints(maxWidth: 1100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppPageHeader(title: l10n.pomodoroTitle),
                  const SizedBox(height: 16),
                  if (wide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 3, child: timer),
                        const SizedBox(width: 16),
                        Expanded(flex: 2, child: stats),
                      ],
                    )
                  else ...[
                    timer,
                    const SizedBox(height: 16),
                    stats,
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

class _FocusStat extends StatelessWidget {
  const _FocusStat({
    required this.value,
    required this.label,
    required this.color,
    required this.icon,
  });

  final String value;
  final String label;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(height: 6),
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          label,
          maxLines: 2,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

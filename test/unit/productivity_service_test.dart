import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/domain/models/enums.dart';
import 'package:taskflow/domain/models/focus_session.dart';
import 'package:taskflow/domain/models/project.dart';
import 'package:taskflow/domain/services/productivity_service.dart';

import '../support/fixtures.dart';

void main() {
  const service = ProductivityService();

  group('ProductivityService.completionRateForDay', () {
    test('returns 62.5% when 5 of 8 tasks due today are done', () {
      final tasks = List.generate(
        8,
        (i) => makeTask(
          id: 't$i',
          dueDate: dayOffset(0),
          status: i < 5 ? TaskStatus.done : TaskStatus.todo,
        ),
      );

      expect(
        service.completionRateForDay(tasks, testToday),
        closeTo(62.5, 0.01),
      );
    });

    test('returns 0 when nothing is scheduled for the day', () {
      final tasks = [makeTask(dueDate: dayOffset(3))];
      expect(service.completionRateForDay(tasks, testToday), 0);
    });
  });

  group('ProductivityService.overdueRate', () {
    test('only counts unfinished tasks past their deadline', () {
      final tasks = [
        makeTask(id: 'a', dueDate: dayOffset(-2)),
        makeTask(id: 'b', dueDate: dayOffset(-2)),
        makeTask(id: 'c', dueDate: dayOffset(-2), status: TaskStatus.done),
        makeTask(id: 'd', dueDate: dayOffset(1)),
      ];

      // 2 overdue out of 3 open tasks.
      expect(service.overdueRate(tasks, testToday), closeTo(66.67, 0.01));
    });
  });

  group('ProductivityService.streakDays', () {
    test('counts consecutive days including today', () {
      final tasks = [
        makeTask(id: 'a', completedAt: dayOffset(0, hour: 8)),
        makeTask(id: 'b', completedAt: dayOffset(-1, hour: 8)),
        makeTask(id: 'c', completedAt: dayOffset(-2, hour: 8)),
        makeTask(id: 'd', completedAt: dayOffset(-5, hour: 8)),
      ];

      expect(service.streakDays(tasks, testToday), 3);
    });

    test('returns 0 when the last completion is older than yesterday', () {
      final tasks = [makeTask(completedAt: dayOffset(-4, hour: 8))];
      expect(service.streakDays(tasks, testToday), 0);
    });
  });

  group('ProductivityService.completedPerDay', () {
    test('buckets completions into 7 day slots, oldest first', () {
      final tasks = [
        makeTask(id: 'a', completedAt: dayOffset(0, hour: 8)),
        makeTask(id: 'b', completedAt: dayOffset(0, hour: 9)),
        makeTask(id: 'c', completedAt: dayOffset(-3, hour: 9)),
        makeTask(id: 'd', completedAt: dayOffset(-9, hour: 9)),
      ];

      final result = service.completedPerDay(tasks, testToday);
      expect(result.length, 7);
      expect(result.last, 2); // today
      expect(result[3], 1); // three days ago
      expect(result.reduce((a, b) => a + b), 3); // the 9-day-old one is out
    });
  });

  group('ProductivityService.focusMinutesPerDay', () {
    test('sums completed focus sessions and ignores breaks', () {
      final sessions = [
        FocusSession(
          id: 'f1',
          startedAt: dayOffset(0, hour: 8),
          durationMinutes: 25,
        ),
        FocusSession(
          id: 'f2',
          startedAt: dayOffset(0, hour: 9),
          durationMinutes: 25,
        ),
        FocusSession(
          id: 'f3',
          startedAt: dayOffset(0, hour: 10),
          durationMinutes: 5,
          type: FocusSessionType.shortBreak,
        ),
        FocusSession(
          id: 'f4',
          startedAt: dayOffset(-1, hour: 9),
          durationMinutes: 50,
        ),
      ];

      final result = service.focusMinutesPerDay(sessions, testToday);
      expect(result.last, 50);
      expect(result[result.length - 2], 50);
      expect(service.totalFocusMinutes(sessions), 100);
    });
  });

  group('ProductivityService.summarizeProject', () {
    test('returns 0% for an empty project', () {
      final project = Project(
        id: 'p1',
        name: 'Empty',
        startDate: testToday,
        deadline: dayOffset(30),
        createdAt: testToday,
      );

      final summary = service.summarizeProject(project, const []);
      expect(summary.totalTasks, 0);
      expect(summary.progress, 0);
    });

    test('returns 65% for 13 of 20 tasks done', () {
      final project = Project(
        id: 'p1',
        name: 'Ôn thi TOEIC',
        startDate: testToday,
        deadline: dayOffset(30),
        createdAt: testToday,
      );
      final tasks = List.generate(
        20,
        (i) => makeTask(
          id: 't$i',
          projectId: 'p1',
          status: i < 13 ? TaskStatus.done : TaskStatus.todo,
        ),
      );

      final summary = service.summarizeProject(project, tasks);
      expect(summary.completedTasks, 13);
      expect(summary.progressPercent, 65);
    });
  });

  group('ProductivityService.priorityTasks', () {
    test('puts overdue tasks first, then by priority', () {
      final tasks = [
        makeTask(id: 'soon', dueDate: dayOffset(2), priority: TaskPriority.low),
        makeTask(
          id: 'overdue',
          dueDate: dayOffset(-1),
          priority: TaskPriority.low,
        ),
        makeTask(
          id: 'high',
          dueDate: dayOffset(3),
          priority: TaskPriority.high,
        ),
      ];

      final ordered = service.priorityTasks(tasks, testToday);
      expect(ordered.first.id, 'overdue');
      expect(ordered[1].id, 'high');
    });
  });

  group('ProductivityService.buildDashboard', () {
    test('aggregates today counters', () {
      final tasks = [
        makeTask(id: 'a', dueDate: dayOffset(0), status: TaskStatus.done),
        makeTask(id: 'b', dueDate: dayOffset(0)),
        makeTask(id: 'c', dueDate: dayOffset(0), status: TaskStatus.inProgress),
        makeTask(id: 'd', dueDate: dayOffset(-2)),
      ];

      final stats = service.buildDashboard(
        tasks: tasks,
        sessions: const [],
        projects: const [],
        now: testToday,
      );

      expect(stats.todayTasks, 3);
      expect(stats.completedToday, 1);
      expect(stats.overdue, 1);
      expect(stats.weeklyCompleted.length, 7);
    });
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/utils/date_x.dart';
import 'package:taskflow/domain/models/enums.dart';
import 'package:taskflow/domain/models/task.dart';

import '../support/fixtures.dart';

void main() {
  group('Task model', () {
    test('round-trips through JSON without losing data', () {
      final task = makeTask(
        id: 'task-1',
        title: 'Ôn tập TOEIC Part 5',
        projectId: 'p-toeic',
        dueDate: dayOffset(2),
        priority: TaskPriority.high,
        status: TaskStatus.inProgress,
        progress: 50,
        labels: const ['Học tập'],
        subtasks: const [
          SubTask(id: 's1', title: 'Câu 1-10', done: true),
          SubTask(id: 's2', title: 'Câu 11-20'),
        ],
      );

      final restored = Task.fromJson(task.toJson());

      expect(restored.id, task.id);
      expect(restored.title, task.title);
      expect(restored.projectId, 'p-toeic');
      expect(restored.priority, TaskPriority.high);
      expect(restored.status, TaskStatus.inProgress);
      expect(restored.progress, 50);
      expect(restored.labels, ['Học tập']);
      expect(restored.subtasks.length, 2);
      expect(restored.subtasks.first.done, isTrue);
      expect(restored.dueDate, task.dueDate);
    });

    test('withStatus(done) forces 100% and stamps completedAt', () {
      final task = makeTask(progress: 30);
      final done = task.withStatus(TaskStatus.done);

      expect(done.isDone, isTrue);
      expect(done.effectiveProgress, 100);
      expect(done.completedAt, isNotNull);

      final reopened = done.withStatus(TaskStatus.todo);
      expect(reopened.completedAt, isNull);
      expect(reopened.isDone, isFalse);
    });

    test(
      'isOverdueAt ignores finished tasks and respects date-only compare',
      () {
        final overdue = makeTask(dueDate: dayOffset(-1, hour: 23));
        expect(overdue.isOverdueAt(testToday), isTrue);

        final finished = makeTask(
          dueDate: dayOffset(-1),
          status: TaskStatus.done,
        );
        expect(finished.isOverdueAt(testToday), isFalse);

        final dueToday = makeTask(dueDate: dayOffset(0, hour: 8));
        expect(dueToday.isOverdueAt(testToday), isFalse);
        expect(dueToday.isDueTodayAt(testToday), isTrue);
        expect(dueToday.isDueTomorrowAt(testToday), isFalse);
      },
    );

    test('subtask progress helpers are consistent', () {
      final task = makeTask(
        subtasks: const [
          SubTask(id: 'a', title: 'A', done: true),
          SubTask(id: 'b', title: 'B', done: true),
          SubTask(id: 'c', title: 'C'),
          SubTask(id: 'd', title: 'D'),
        ],
      );

      expect(task.completedSubtasks, 2);
      expect(task.subtaskRatio, 0.5);
    });
  });

  group('date helpers', () {
    test('startOfWeek returns Monday', () {
      final wednesday = DateTime(2026, 12, 2);
      expect(startOfWeek(wednesday).weekday, DateTime.monday);
      expect(startOfWeek(wednesday).day, 30);
    });

    test('daysBetween ignores the time component', () {
      expect(
        daysBetween(DateTime(2026, 12, 2, 23), DateTime(2026, 12, 5, 1)),
        3,
      );
    });

    test('splitMinutes splits hours and minutes', () {
      final parts = splitMinutes(150);
      expect(parts.hours, 2);
      expect(parts.minutes, 30);
    });
  });
}

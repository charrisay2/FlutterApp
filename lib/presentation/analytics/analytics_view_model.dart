import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../domain/services/productivity_service.dart';
import '../focus/focus_view_model.dart';
import '../projects/projects_view_model.dart';
import '../tasks/tasks_view_model.dart';

/// Pre-computed analytics for the analytics screen.
final analyticsViewModelProvider = Provider<AnalyticsData>((ref) {
  final tasks = ref.watch(tasksViewModelProvider).all;
  final projects = ref.watch(projectsViewModelProvider);
  final sessions = ref.watch(focusSessionsProvider);
  final service = ref.watch(productivityServiceProvider);

  return service.buildAnalytics(
    tasks: tasks,
    sessions: sessions,
    projects: projects,
    now: DateTime.now(),
  );
});

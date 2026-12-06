import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/id_generator.dart';
import '../../data/providers.dart';
import '../../domain/models/project.dart';
import '../tasks/tasks_view_model.dart';

/// Projects plus their computed progress.
class ProjectsViewModel extends Notifier<List<Project>> {
  @override
  List<Project> build() {
    final repository = ref.watch(projectRepositoryProvider);

    var alive = true;
    final subscription = repository.watch().listen((items) {
      if (!alive) return;
      state = items;
    });
    ref.onDispose(() {
      alive = false;
      subscription.cancel();
    });

    return repository.readAll();
  }

  Future<void> save(Project project) async {
    await ref.read(projectRepositoryProvider).upsert(project);
    state = ref.read(projectRepositoryProvider).readAll();
  }

  Future<void> delete(String id) async {
    await ref.read(projectRepositoryProvider).deleteById(id);
    state = ref.read(projectRepositoryProvider).readAll();
  }

  Future<Project> create({
    required String name,
    String description = '',
    required int colorValue,
    required DateTime startDate,
    required DateTime deadline,
    String iconKey = 'folder',
  }) async {
    final project = Project(
      id: idGenerator.next('project'),
      name: name.trim(),
      description: description.trim(),
      colorValue: colorValue,
      iconKey: iconKey,
      startDate: startDate,
      deadline: deadline,
      createdAt: DateTime.now(),
    );
    await save(project);
    return project;
  }
}

final projectsViewModelProvider =
    NotifierProvider<ProjectsViewModel, List<Project>>(ProjectsViewModel.new);

/// Project + task statistics, recomputed whenever tasks or projects change.
final projectSummariesProvider = Provider<List<ProjectSummary>>((ref) {
  final projects = ref.watch(projectsViewModelProvider);
  final tasks = ref.watch(tasksViewModelProvider).all;
  final service = ref.watch(productivityServiceProvider);
  return service.summarizeProjects(projects, tasks)
    ..sort((a, b) => b.project.createdAt.compareTo(a.project.createdAt));
});

final projectSummaryByIdProvider = Provider.family<ProjectSummary?, String>((
  ref,
  id,
) {
  final summaries = ref.watch(projectSummariesProvider);
  for (final summary in summaries) {
    if (summary.project.id == id) return summary;
  }
  return null;
});

/// Fast id -> project lookup used by task widgets.
final projectLookupProvider = Provider<Map<String, Project>>((ref) {
  final projects = ref.watch(projectsViewModelProvider);
  return {for (final project in projects) project.id: project};
});

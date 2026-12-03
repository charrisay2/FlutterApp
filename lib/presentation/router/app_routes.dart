/// Central route table + typed route objects.
///
/// Navigation never uses raw strings at call sites: `context.go(const
/// ProjectDetailRoute(id: '...').location)`. The compiler catches typos and
/// missing parameters, which is the "type-safe navigation" requirement.
library;

class AppRoutes {
  const AppRoutes._();

  static const String login = '/login';
  static const String dashboard = '/dashboard';
  static const String tasks = '/tasks';
  static const String projects = '/projects';
  static const String projectDetailPattern = '/projects/:id';
  static const String kanban = '/kanban';
  static const String calendar = '/calendar';
  static const String pomodoro = '/pomodoro';
  static const String analytics = '/analytics';
  static const String notes = '/notes';
  static const String notifications = '/notifications';
  static const String settings = '/settings';
  static const String search = '/search';

  static String projectDetail(String id) => '$projects/$id';
}

sealed class AppRoute {
  const AppRoute();

  String get location;
}

final class LoginRoute extends AppRoute {
  const LoginRoute();

  @override
  String get location => AppRoutes.login;
}

final class DashboardRoute extends AppRoute {
  const DashboardRoute();

  @override
  String get location => AppRoutes.dashboard;
}

final class TasksRoute extends AppRoute {
  const TasksRoute();

  @override
  String get location => AppRoutes.tasks;
}

final class ProjectsRoute extends AppRoute {
  const ProjectsRoute();

  @override
  String get location => AppRoutes.projects;
}

final class ProjectDetailRoute extends AppRoute {
  const ProjectDetailRoute({required this.id});

  final String id;

  @override
  String get location => AppRoutes.projectDetail(id);
}

final class KanbanRoute extends AppRoute {
  const KanbanRoute();

  @override
  String get location => AppRoutes.kanban;
}

final class CalendarRoute extends AppRoute {
  const CalendarRoute();

  @override
  String get location => AppRoutes.calendar;
}

final class PomodoroRoute extends AppRoute {
  const PomodoroRoute();

  @override
  String get location => AppRoutes.pomodoro;
}

final class AnalyticsRoute extends AppRoute {
  const AnalyticsRoute();

  @override
  String get location => AppRoutes.analytics;
}

final class NotesRoute extends AppRoute {
  const NotesRoute();

  @override
  String get location => AppRoutes.notes;
}

final class NotificationsRoute extends AppRoute {
  const NotificationsRoute();

  @override
  String get location => AppRoutes.notifications;
}

final class SettingsRoute extends AppRoute {
  const SettingsRoute();

  @override
  String get location => AppRoutes.settings;
}

final class SearchRoute extends AppRoute {
  const SearchRoute();

  @override
  String get location => AppRoutes.search;
}

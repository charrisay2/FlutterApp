import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/models/user_settings.dart';
import '../analytics/analytics_screen.dart';
import '../auth/auth_view_model.dart';
import '../auth/login_screen.dart';
import '../calendar/calendar_screen.dart';
import '../dashboard/dashboard_screen.dart';
import '../focus/pomodoro_screen.dart';
import '../kanban/kanban_screen.dart';
import '../notes/notes_screen.dart';
import '../notifications/notifications_screen.dart';
import '../projects/project_detail_screen.dart';
import '../projects/projects_screen.dart';
import '../search/search_screen.dart';
import '../settings/settings_screen.dart';
import '../shell/app_shell.dart';
import '../tasks/tasks_screen.dart';
import 'app_routes.dart';

/// Fade + slight slide transition shared by every route (Animation requirement).
CustomTransitionPage<void> _page(Widget child, GoRouterState state) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 260),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.02),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

final routerProvider = Provider<GoRouter>((ref) {
  final auth = ValueNotifier<AppUser?>(ref.read(authViewModelProvider));
  ref.listen<AppUser?>(authViewModelProvider, (_, next) => auth.value = next);
  ref.onDispose(auth.dispose);

  final router = GoRouter(
    initialLocation: AppRoutes.dashboard,
    refreshListenable: auth,
    redirect: (context, state) {
      final signedIn = auth.value != null;
      final atLogin = state.matchedLocation == AppRoutes.login;
      if (!signedIn) return atLogin ? null : AppRoutes.login;
      if (atLogin) return AppRoutes.dashboard;
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.dashboard,
            pageBuilder: (context, state) =>
                _page(const DashboardScreen(), state),
          ),
          GoRoute(
            path: AppRoutes.tasks,
            pageBuilder: (context, state) => _page(const TasksScreen(), state),
          ),
          GoRoute(
            path: AppRoutes.projects,
            pageBuilder: (context, state) =>
                _page(const ProjectsScreen(), state),
            routes: [
              GoRoute(
                path: ':id',
                pageBuilder: (context, state) => _page(
                  ProjectDetailScreen(
                    projectId: state.pathParameters['id'] ?? '',
                  ),
                  state,
                ),
              ),
            ],
          ),
          GoRoute(
            path: AppRoutes.kanban,
            pageBuilder: (context, state) => _page(const KanbanScreen(), state),
          ),
          GoRoute(
            path: AppRoutes.calendar,
            pageBuilder: (context, state) =>
                _page(const CalendarScreen(), state),
          ),
          GoRoute(
            path: AppRoutes.pomodoro,
            pageBuilder: (context, state) =>
                _page(const PomodoroScreen(), state),
          ),
          GoRoute(
            path: AppRoutes.analytics,
            pageBuilder: (context, state) =>
                _page(const AnalyticsScreen(), state),
          ),
          GoRoute(
            path: AppRoutes.notes,
            pageBuilder: (context, state) => _page(const NotesScreen(), state),
          ),
          GoRoute(
            path: AppRoutes.notifications,
            pageBuilder: (context, state) =>
                _page(const NotificationsScreen(), state),
          ),
          GoRoute(
            path: AppRoutes.settings,
            pageBuilder: (context, state) =>
                _page(const SettingsScreen(), state),
          ),
          GoRoute(
            path: AppRoutes.search,
            pageBuilder: (context, state) => _page(const SearchScreen(), state),
          ),
        ],
      ),
    ],
  );

  ref.onDispose(router.dispose);
  return router;
});

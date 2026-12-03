import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/app_localizations.dart';
import '../auth/auth_view_model.dart';
import '../notifications/notifications_view_model.dart';
import '../router/app_routes.dart';
import '../settings/settings_view_model.dart';

/// Breakpoints used by the responsive layout.
class Breakpoints {
  const Breakpoints._();

  /// Desktop/web: permanent sidebar with labels.
  static const double expanded = 1180;

  /// Tablet: collapsed icon rail.
  static const double medium = 760;
}

class NavEntry {
  const NavEntry({
    required this.location,
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  final String location;
  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

List<NavEntry> navEntries(AppLocalizations l10n) => [
  NavEntry(
    location: AppRoutes.dashboard,
    icon: Icons.dashboard_outlined,
    selectedIcon: Icons.dashboard_rounded,
    label: l10n.navDashboard,
  ),
  NavEntry(
    location: AppRoutes.tasks,
    icon: Icons.check_circle_outline,
    selectedIcon: Icons.check_circle,
    label: l10n.navTasks,
  ),
  NavEntry(
    location: AppRoutes.projects,
    icon: Icons.folder_outlined,
    selectedIcon: Icons.folder,
    label: l10n.navProjects,
  ),
  NavEntry(
    location: AppRoutes.kanban,
    icon: Icons.view_kanban_outlined,
    selectedIcon: Icons.view_kanban,
    label: l10n.navKanban,
  ),
  NavEntry(
    location: AppRoutes.calendar,
    icon: Icons.calendar_today_outlined,
    selectedIcon: Icons.calendar_today,
    label: l10n.navCalendar,
  ),
  NavEntry(
    location: AppRoutes.pomodoro,
    icon: Icons.timer_outlined,
    selectedIcon: Icons.timer,
    label: l10n.navPomodoro,
  ),
  NavEntry(
    location: AppRoutes.analytics,
    icon: Icons.insights_outlined,
    selectedIcon: Icons.insights,
    label: l10n.navAnalytics,
  ),
  NavEntry(
    location: AppRoutes.notes,
    icon: Icons.sticky_note_2_outlined,
    selectedIcon: Icons.sticky_note_2,
    label: l10n.navNotes,
  ),
];

String initialsOf(String name) {
  final parts = name.trim().split(RegExp(r'\s+'));
  if (parts.isEmpty || parts.first.isEmpty) return 'TF';
  String head(String value) => value.isEmpty ? '' : value.substring(0, 1);
  final result = parts.length == 1
      ? head(parts.first)
      : head(parts.first) + head(parts.last);
  return result.toUpperCase();
}

/// Responsive chrome: sidebar on web/desktop, bottom navigation on phones.
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  void _openMoreMenu() {
    final l10n = AppLocalizations.of(context);
    final entries = navEntries(l10n);
    final extras = <NavEntry>[
      entries[2],
      entries[3],
      entries[5],
      entries[7],
      NavEntry(
        location: AppRoutes.notifications,
        icon: Icons.notifications_none,
        selectedIcon: Icons.notifications,
        label: l10n.navNotifications,
      ),
      NavEntry(
        location: AppRoutes.settings,
        icon: Icons.settings_outlined,
        selectedIcon: Icons.settings,
        label: l10n.navSettings,
      ),
    ];

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.only(bottom: 12),
          children: [
            for (final entry in extras)
              ListTile(
                leading: Icon(entry.icon),
                title: Text(entry.label),
                onTap: () {
                  Navigator.of(context).pop();
                  context.go(entry.location);
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    final width = MediaQuery.sizeOf(context).width;
    final expanded = width >= Breakpoints.expanded;
    final medium = width >= Breakpoints.medium;

    return Scaffold(
      key: _scaffoldKey,
      body: SafeArea(
        bottom: false,
        child: Row(
          children: [
            if (medium) _Sidebar(expanded: expanded, currentLocation: location),
            Expanded(
              child: Column(
                children: [
                  _TopBar(compact: !medium),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      child: widget.child,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: medium
          ? null
          : _MobileNavigation(currentLocation: location, onMore: _openMoreMenu),
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({required this.expanded, required this.currentLocation});

  final bool expanded;
  final String currentLocation;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final entries = navEntries(l10n);

    return Container(
      width: expanded ? 252 : 84,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          right: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(expanded ? 20 : 16, 18, 16, 10),
            child: expanded
                ? Row(
                    children: [
                      const LogoMark(),
                      const SizedBox(width: 10),
                      Text(
                        l10n.appName,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ],
                  )
                : const Center(child: LogoMark()),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              children: [
                for (final entry in entries)
                  SidebarTile(
                    entry: entry,
                    expanded: expanded,
                    selected: currentLocation.startsWith(entry.location),
                  ),
                const SizedBox(height: 8),
                const Divider(),
                const SizedBox(height: 8),
                SidebarTile(
                  entry: NavEntry(
                    location: AppRoutes.settings,
                    icon: Icons.settings_outlined,
                    selectedIcon: Icons.settings,
                    label: l10n.navSettings,
                  ),
                  expanded: expanded,
                  selected: currentLocation.startsWith(AppRoutes.settings),
                ),
              ],
            ),
          ),
          if (expanded) const SidebarUserCard(),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class SidebarTile extends StatelessWidget {
  const SidebarTile({
    super.key,
    required this.entry,
    required this.expanded,
    required this.selected,
  });

  final NavEntry entry;
  final bool expanded;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = selected
        ? theme.colorScheme.primary
        : theme.colorScheme.onSurfaceVariant;

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: selected
            ? theme.colorScheme.primary.withValues(alpha: 0.12)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => context.go(entry.location),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: expanded ? 12 : 0,
              vertical: 11,
            ),
            child: Row(
              mainAxisAlignment: expanded
                  ? MainAxisAlignment.start
                  : MainAxisAlignment.center,
              children: [
                Icon(
                  selected ? entry.selectedIcon : entry.icon,
                  size: 20,
                  color: color,
                ),
                if (expanded) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      entry.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: color,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SidebarUserCard extends ConsumerWidget {
  const SidebarUserCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final settings = ref.watch(settingsViewModelProvider);
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: theme.colorScheme.primary.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: theme.colorScheme.primary,
              child: Text(
                initialsOf(settings.displayName),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    settings.displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelLarge,
                  ),
                  Text(
                    settings.email,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class LogoMark extends StatelessWidget {
  const LogoMark({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF6C5CE7), Color(0xFF00B894)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Icon(Icons.bolt, color: Colors.white, size: 20),
    );
  }
}

class _TopBar extends ConsumerWidget {
  const _TopBar({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final unread = ref.watch(unreadNotificationCountProvider);
    final settings = ref.watch(settingsViewModelProvider);

    return Container(
      height: 66,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          if (compact) ...[
            const LogoMark(),
            const Spacer(),
          ] else
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: InkWell(
                    onTap: () => context.go(AppRoutes.search),
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      height: 42,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest
                            .withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: theme.colorScheme.outlineVariant,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.search,
                            size: 18,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              l10n.searchHint,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          if (compact)
            IconButton(
              tooltip: l10n.navSearch,
              onPressed: () => context.go(AppRoutes.search),
              icon: const Icon(Icons.search),
            ),
          IconWithBadge(
            icon: Icons.notifications_none_rounded,
            count: unread,
            tooltip: l10n.navNotifications,
            onTap: () => context.go(AppRoutes.notifications),
          ),
          PopupMenuButton<String>(
            tooltip: l10n.navSettings,
            offset: const Offset(0, 44),
            onSelected: (value) async {
              if (value == 'settings') {
                context.go(AppRoutes.settings);
              } else if (value == 'signout') {
                await ref.read(authViewModelProvider.notifier).signOut();
                if (context.mounted) context.go(AppRoutes.login);
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(value: 'settings', child: Text(l10n.navSettings)),
              PopupMenuItem(value: 'signout', child: Text(l10n.logout)),
            ],
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: CircleAvatar(
                radius: 17,
                backgroundColor: theme.colorScheme.primary,
                child: Text(
                  initialsOf(settings.displayName),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class IconWithBadge extends StatelessWidget {
  const IconWithBadge({
    super.key,
    required this.icon,
    required this.count,
    required this.onTap,
    this.tooltip,
  });

  final IconData icon;
  final int count;
  final VoidCallback onTap;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton(tooltip: tooltip, onPressed: onTap, icon: Icon(icon)),
        if (count > 0)
          Positioned(
            right: 4,
            top: 4,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.error,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$count',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _MobileNavigation extends StatelessWidget {
  const _MobileNavigation({
    required this.currentLocation,
    required this.onMore,
  });

  final String currentLocation;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final entries = navEntries(l10n);
    final primary = [entries[0], entries[1], entries[4], entries[6]];

    var selectedIndex = primary.indexWhere(
      (e) => currentLocation.startsWith(e.location),
    );
    if (selectedIndex < 0) selectedIndex = 0;

    return NavigationBar(
      selectedIndex: selectedIndex,
      onDestinationSelected: (index) {
        if (index >= primary.length) {
          onMore();
          return;
        }
        context.go(primary[index].location);
      },
      destinations: [
        for (final entry in primary)
          NavigationDestination(
            icon: Icon(entry.icon),
            selectedIcon: Icon(entry.selectedIcon),
            label: entry.label,
          ),
        NavigationDestination(
          icon: const Icon(Icons.more_horiz),
          selectedIcon: const Icon(Icons.more_horiz),
          label: l10n.more,
        ),
      ],
    );
  }
}

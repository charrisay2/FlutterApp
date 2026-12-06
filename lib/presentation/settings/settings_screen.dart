import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_view_model.dart';
import '../common/widgets.dart';
import '../router/app_routes.dart';
import '../shell/app_shell.dart' show initialsOf;
import 'settings_view_model.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final settings = ref.watch(settingsViewModelProvider);
    final status = ref.watch(firebaseStatusProvider);
    final notifier = ref.read(settingsViewModelProvider.notifier);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppPageHeader(title: l10n.settingsTitle),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: theme.colorScheme.primary,
                        child: Text(
                          initialsOf(settings.displayName),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 18,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              settings.displayName,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              settings.email,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton.filledTonal(
                        onPressed: () => _showProfileDialog(context, ref),
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        tooltip: l10n.edit,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _SettingsCard(
                title: l10n.appearance,
                children: [
                  _RowLabel(
                    icon: Icons.brightness_6_outlined,
                    label: l10n.themeMode,
                  ),
                  const SizedBox(height: 10),
                  SegmentedButton<ThemeMode>(
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(
                        value: ThemeMode.system,
                        label: Text(l10n.themeSystem),
                        icon: const Icon(Icons.brightness_auto, size: 16),
                      ),
                      ButtonSegment(
                        value: ThemeMode.light,
                        label: Text(l10n.themeLight),
                        icon: const Icon(Icons.light_mode, size: 16),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        label: Text(l10n.themeDark),
                        icon: const Icon(Icons.dark_mode, size: 16),
                      ),
                    ],
                    selected: {settings.themeMode},
                    onSelectionChanged: (value) =>
                        notifier.setThemeMode(value.first),
                  ),
                  const SizedBox(height: 18),
                  _RowLabel(icon: Icons.translate, label: l10n.language),
                  const SizedBox(height: 10),
                  SegmentedButton<String>(
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(value: 'vi', label: Text(l10n.languageVi)),
                      ButtonSegment(value: 'en', label: Text(l10n.languageEn)),
                    ],
                    selected: {settings.localeCode},
                    onSelectionChanged: (value) =>
                        notifier.setLocale(value.first),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _SettingsCard(
                title: l10n.notificationsSection,
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: settings.notificationsEnabled,
                    onChanged: notifier.setNotificationsEnabled,
                    title: Text(l10n.enableNotifications),
                    secondary: const Icon(Icons.notifications_active_outlined),
                  ),
                  const Divider(),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.schedule),
                    title: Text(l10n.reminder),
                    trailing: DropdownButton<int>(
                      value: settings.reminderLeadMinutes,
                      underline: const SizedBox.shrink(),
                      items: [
                        for (final minutes in const [10, 30, 60, 120])
                          DropdownMenuItem(
                            value: minutes,
                            child: Text(l10n.reminderLead(minutes)),
                          ),
                      ],
                      onChanged: (value) {
                        if (value != null) notifier.setReminderLead(value);
                      },
                    ),
                  ),
                  const Divider(),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: settings.biometricLock,
                    onChanged: notifier.setBiometricLock,
                    title: Text(l10n.biometric),
                    subtitle: Text(
                      l10n.optional,
                      style: theme.textTheme.labelSmall,
                    ),
                    secondary: const Icon(Icons.fingerprint),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _SettingsCard(
                title: l10n.pomodoroSettings,
                children: [
                  _NumberStepper(
                    label: l10n.focusDuration,
                    value: settings.focusMinutes,
                    onChanged: (value) => notifier.setPomodoro(focus: value),
                  ),
                  const Divider(),
                  _NumberStepper(
                    label: l10n.shortBreakDuration,
                    value: settings.shortBreakMinutes,
                    onChanged: (value) =>
                        notifier.setPomodoro(shortBreak: value),
                  ),
                  const Divider(),
                  _NumberStepper(
                    label: l10n.longBreakDuration,
                    value: settings.longBreakMinutes,
                    onChanged: (value) =>
                        notifier.setPomodoro(longBreak: value),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _SettingsCard(
                title: l10n.about,
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.info_outline),
                    title: Text(l10n.appName),
                    subtitle: Text(l10n.appTagline),
                  ),
                  const Divider(),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      status.isCloud
                          ? Icons.cloud_done_outlined
                          : Icons.cloud_off_outlined,
                      color: status.isCloud ? const Color(0xFF00B894) : null,
                    ),
                    title: Text(l10n.cloudSync),
                    subtitle: Text(status.label),
                    trailing: status.isCloud
                        ? const Icon(
                            Icons.check_circle,
                            size: 18,
                            color: Color(0xFF00B894),
                          )
                        : null,
                  ),
                  const Divider(),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.tag),
                    title: Text(l10n.version),
                    trailing: const Text('1.0.0+1'),
                  ),
                  const Divider(),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.code),
                    title: const Text('Flutter · Material 3 · MVVM · Riverpod'),
                    subtitle: const Text(
                      'GoRouter · fl_chart · table_calendar',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _SettingsCard(
                title: l10n.dataSection,
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.restart_alt),
                    title: Text(l10n.resetData),
                    onTap: () async {
                      final confirmed = await confirmDialog(
                        context,
                        title: l10n.resetData,
                        message: l10n.resetDataConfirm,
                        confirmLabel: l10n.confirm,
                        cancelLabel: l10n.cancel,
                      );
                      if (!confirmed) return;
                      await notifier.resetDemoData();
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.settingsSaved)),
                      );
                    },
                  ),
                  const Divider(),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.logout, color: AppTheme.danger),
                    title: Text(
                      l10n.logout,
                      style: const TextStyle(color: AppTheme.danger),
                    ),
                    onTap: () async {
                      final confirmed = await confirmDialog(
                        context,
                        title: l10n.logout,
                        message: l10n.signOutConfirm,
                        confirmLabel: l10n.logout,
                        cancelLabel: l10n.cancel,
                      );
                      if (!confirmed) return;
                      await ref.read(authViewModelProvider.notifier).signOut();
                      if (context.mounted) {
                        context.go(const LoginRoute().location);
                      }
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showProfileDialog(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.read(settingsViewModelProvider);
    final nameController = TextEditingController(text: settings.displayName);
    final emailController = TextEditingController(text: settings.email);

    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.profile),
        content: SizedBox(
          width: 380,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: InputDecoration(labelText: l10n.accountName),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: emailController,
                decoration: InputDecoration(labelText: l10n.accountEmail),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () async {
              await ref
                  .read(settingsViewModelProvider.notifier)
                  .setProfile(
                    displayName: nameController.text.trim(),
                    email: emailController.text.trim(),
                  );
              if (context.mounted) Navigator.of(context).pop();
            },
            child: Text(l10n.save),
          ),
        ],
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title.toUpperCase(),
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                letterSpacing: 0.8,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),
            ...children,
            const SizedBox(height: 6),
          ],
        ),
      ),
    );
  }
}

class _RowLabel extends StatelessWidget {
  const _RowLabel({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, size: 18, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: 10),
        Text(
          label,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _NumberStepper extends StatelessWidget {
  const _NumberStepper({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(child: Text(label, style: theme.textTheme.bodyMedium)),
          IconButton.filledTonal(
            onPressed: value <= 5 ? null : () => onChanged(value - 5),
            icon: const Icon(Icons.remove, size: 16),
          ),
          SizedBox(
            width: 58,
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          IconButton.filledTonal(
            onPressed: value >= 120 ? null : () => onChanged(value + 5),
            icon: const Icon(Icons.add, size: 16),
          ),
        ],
      ),
    );
  }
}

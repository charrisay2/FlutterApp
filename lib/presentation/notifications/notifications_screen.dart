import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import '../common/formatters.dart';
import '../common/labels.dart';
import '../common/widgets.dart';
import 'notifications_view_model.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final items = ref.watch(notificationsViewModelProvider);
    final notifier = ref.read(notificationsViewModelProvider.notifier);
    final unread = items.where((n) => !n.read).length;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 860),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppPageHeader(
                title: l10n.notificationsTitle,
                subtitle: l10n.unreadLabel(unread),
                actions: [
                  OutlinedButton.icon(
                    onPressed: unread == 0 ? null : notifier.markAllRead,
                    icon: const Icon(Icons.done_all, size: 18),
                    label: Text(l10n.markAllRead),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Card(
                child: items.isEmpty
                    ? EmptyState(
                        icon: Icons.notifications_none,
                        title: l10n.noNotifications,
                        message: l10n.noNotificationsHint,
                      )
                    : Column(
                        children: [
                          for (var i = 0; i < items.length; i++) ...[
                            Padding(
                              padding: const EdgeInsets.fromLTRB(
                                16,
                                14,
                                16,
                                14,
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(9),
                                    decoration: BoxDecoration(
                                      color: items[i].type.color.withValues(
                                        alpha: 0.12,
                                      ),
                                      borderRadius: BorderRadius.circular(11),
                                    ),
                                    child: Icon(
                                      items[i].type.icon,
                                      size: 18,
                                      color: items[i].type.color,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                items[i].type.label(l10n),
                                                style: theme
                                                    .textTheme
                                                    .bodyMedium
                                                    ?.copyWith(
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                              ),
                                            ),
                                            if (!items[i].read)
                                              Container(
                                                width: 8,
                                                height: 8,
                                                decoration: BoxDecoration(
                                                  color:
                                                      theme.colorScheme.primary,
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          items[i].body,
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                                color: theme
                                                    .colorScheme
                                                    .onSurfaceVariant,
                                                height: 1.4,
                                              ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          Fmt.dateTime(items[i].createdAt),
                                          style: theme.textTheme.labelSmall
                                              ?.copyWith(
                                                color: theme
                                                    .colorScheme
                                                    .onSurfaceVariant,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (i != items.length - 1) const Divider(),
                          ],
                        ],
                      ),
              ),
              const SizedBox(height: 12),
              if (items.isNotEmpty)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: notifier.clear,
                    icon: const Icon(Icons.delete_sweep_outlined, size: 18),
                    label: Text(l10n.delete),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

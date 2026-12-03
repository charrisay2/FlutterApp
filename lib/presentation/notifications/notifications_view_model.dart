import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/id_generator.dart';
import '../../data/providers.dart';
import '../../domain/models/app_notification.dart';
import '../../domain/models/enums.dart';

class NotificationsViewModel extends Notifier<List<AppNotification>> {
  @override
  List<AppNotification> build() => _reload();

  List<AppNotification> _reload() {
    final items = [...ref.read(notificationRepositoryProvider).readAll()];
    items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return items;
  }

  Future<void> add({
    required AppNotificationType type,
    required String title,
    required String body,
    String? taskId,
  }) async {
    await ref
        .read(notificationRepositoryProvider)
        .add(
          AppNotification(
            id: idGenerator.next('notif'),
            type: type,
            title: title,
            body: body,
            createdAt: DateTime.now(),
            taskId: taskId,
          ),
        );
    state = _reload();
  }

  Future<void> markAllRead() async {
    await ref.read(notificationRepositoryProvider).markAllRead();
    state = _reload();
  }

  Future<void> clear() async {
    await ref.read(notificationRepositoryProvider).clear();
    state = const [];
  }
}

final notificationsViewModelProvider =
    NotifierProvider<NotificationsViewModel, List<AppNotification>>(
      NotificationsViewModel.new,
    );

final unreadNotificationCountProvider = Provider<int>(
  (ref) =>
      ref.watch(notificationsViewModelProvider).where((n) => !n.read).length,
);

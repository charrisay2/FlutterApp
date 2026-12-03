import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taskflow/data/local/local_repositories.dart';
import 'package:taskflow/data/local/local_store.dart';
import 'package:taskflow/domain/models/enums.dart';

import '../support/fixtures.dart';

void main() {
  late LocalStore store;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    store = await LocalStore.open();
  });

  test('LocalStore seeds demo data on first open', () {
    expect(store.isSeeded, isTrue);
    expect(store.readList(LocalStore.tasksKey), isNotEmpty);
    expect(
      store.readList(LocalStore.projectsKey).length,
      greaterThanOrEqualTo(5),
    );
  });

  test('task repository upserts, updates and deletes', () async {
    final repo = LocalTaskRepository(store);
    final before = repo.readAll().length;

    final created = makeTask(id: 'new-task', title: 'Viết báo cáo');
    await repo.upsert(created);
    expect(repo.readAll().length, before + 1);
    expect(repo.readAll().first.title, 'Viết báo cáo');

    await repo.upsert(created.copyWith(status: TaskStatus.done, progress: 100));
    final updated = repo.readAll().firstWhere((t) => t.id == 'new-task');
    expect(updated.isDone, isTrue);

    await repo.deleteById('new-task');
    expect(repo.readAll().any((t) => t.id == 'new-task'), isFalse);
    expect(repo.readAll().length, before);
  });

  test('settings repository persists the chosen theme and locale', () async {
    final repo = LocalSettingsRepository(store);
    final initial = repo.read();
    expect(initial.localeCode, 'vi');

    await repo.save(initial.copyWith(localeCode: 'en', focusMinutes: 30));
    final reloaded = repo.read();

    expect(reloaded.localeCode, 'en');
    expect(reloaded.focusMinutes, 30);
  });

  test('notification repository marks everything as read', () async {
    final repo = LocalNotificationRepository(store);
    expect(repo.readAll(), isNotEmpty);

    await repo.markAllRead();
    expect(repo.readAll().every((n) => n.read), isTrue);
  });

  test('auth repository signs in and out in demo mode', () async {
    final repo = LocalAuthRepository(store);
    expect(repo.currentUser(), isNull);

    final user = await repo.signInWithGoogle();
    expect(user.email, contains('@'));
    expect(repo.currentUser()?.id, user.id);

    await repo.signOut();
    expect(repo.currentUser(), isNull);
  });
}

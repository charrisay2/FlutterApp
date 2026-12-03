import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'data/local/local_store.dart';
import 'data/providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Demo/offline mode: everything is persisted locally and seeded on first run.
  // To use Cloud Firestore instead, swap the repository providers in
  // `data/providers.dart` (see docs/firebase_integration.md).
  final store = await LocalStore.open();

  runApp(
    ProviderScope(
      overrides: [localStoreProvider.overrideWithValue(store)],
      child: const TaskFlowApp(),
    ),
  );
}

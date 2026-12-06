import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'data/local/local_store.dart';
import 'data/providers.dart';
import 'firebase/firebase_bootstrap.dart';
import 'firebase/firebase_config.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Try Firebase first. If `lib/firebase_options.dart` still holds the
  //    template values (or the network is down) this resolves to demo mode and
  //    the app keeps working fully offline.
  final firebaseStatus = await FirebaseBootstrap.initialize();
  FirebaseConfig.logMode();

  // 2. The local store is always opened: it is the demo backend, and it also
  //    keeps a copy of UI preferences if Firebase is unavailable.
  final store = await LocalStore.open();

  runApp(
    ProviderScope(
      overrides: [
        localStoreProvider.overrideWithValue(store),
        firebaseStatusProvider.overrideWithValue(firebaseStatus),
      ],
      child: const TaskFlowApp(),
    ),
  );
}

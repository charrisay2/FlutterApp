import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taskflow/app.dart';
import 'package:taskflow/core/theme/app_theme.dart';
import 'package:taskflow/data/local/local_store.dart';
import 'package:taskflow/data/providers.dart';
import 'package:taskflow/l10n/app_localizations.dart';

/// Fresh, seeded store backed by in-memory preferences.
Future<LocalStore> createTestStore() async {
  SharedPreferences.setMockInitialValues({});
  return LocalStore.open();
}

/// Full app (router + shell) for flow tests.
Widget wrapApp(LocalStore store) => ProviderScope(
  overrides: [localStoreProvider.overrideWithValue(store)],
  child: const TaskFlowApp(),
);

/// A single screen inside a MaterialApp, for isolated widget tests.
Widget wrapScreen(LocalStore store, Widget child) => ProviderScope(
  overrides: [localStoreProvider.overrideWithValue(store)],
  child: MaterialApp(
    locale: const Locale('vi'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    theme: AppTheme.light(),
    home: Scaffold(body: child),
  ),
);

/// Desktop-sized surface so the sidebar layout is used.
void useDesktopSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(1440, 900);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

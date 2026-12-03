import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/data/local/local_store.dart';

import '../support/harness.dart';

void main() {
  testWidgets('login screen is shown before authentication', (tester) async {
    final LocalStore store = await createTestStore();
    await tester.pumpWidget(wrapApp(store));
    await tester.pumpAndSettle();

    expect(find.text('Tiếp tục với Google'), findsOneWidget);
    expect(find.text('Trải nghiệm bản demo'), findsOneWidget);
  });

  testWidgets('Google sign-in opens the dashboard', (tester) async {
    final LocalStore store = await createTestStore();
    await tester.pumpWidget(wrapApp(store));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tiếp tục với Google'));
    await tester.pumpAndSettle();

    // Dashboard KPI labels are visible once the shell is mounted.
    expect(find.text('Việc hôm nay'), findsOneWidget);
    expect(find.text('Hiệu suất 7 ngày'), findsOneWidget);
    expect(find.text('Hoàn thành báo cáo đồ án'), findsWidgets);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/data/local/local_store.dart';
import 'package:taskflow/presentation/dashboard/dashboard_screen.dart';

import '../support/harness.dart';

void main() {
  testWidgets('dashboard renders seeded KPIs and today tasks', (tester) async {
    useDesktopSurface(tester);
    final LocalStore store = await createTestStore();

    await tester.pumpWidget(wrapScreen(store, const DashboardScreen()));
    await tester.pumpAndSettle();

    // 8 tasks are due today in the demo dataset, 5 of them completed.
    expect(find.text('Việc hôm nay'), findsOneWidget);
    expect(find.text('8'), findsWidgets);
    expect(find.text('62.5%'), findsWidgets);
    expect(find.text('2 giờ 30 phút'), findsWidgets);
    expect(find.text('Ôn tập TOEIC Part 5'), findsWidgets);
    expect(find.text('Dự án đang thực hiện'), findsOneWidget);
  });
}

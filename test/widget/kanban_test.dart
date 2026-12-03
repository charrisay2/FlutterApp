import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/data/local/local_store.dart';
import 'package:taskflow/presentation/kanban/kanban_screen.dart';

import '../support/harness.dart';

void main() {
  testWidgets('kanban board shows the four status columns', (tester) async {
    useDesktopSurface(tester);
    final LocalStore store = await createTestStore();

    await tester.pumpWidget(wrapScreen(store, const KanbanScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Cần làm'), findsWidgets);
    expect(find.text('Đang làm'), findsWidgets);
    expect(find.text('Kiểm tra'), findsWidgets);
    expect(find.text('Hoàn thành'), findsWidgets);
    expect(find.text('Hoàn thành báo cáo đồ án'), findsOneWidget);
  });
}

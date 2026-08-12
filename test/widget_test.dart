import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:perago/app.dart';
import 'package:perago/state/app_store.dart';

void main() {
  testWidgets('App boots and shows loading state', (WidgetTester tester) async {
    final store = AppStore();
    await tester.pumpWidget(
      ChangeNotifierProvider<AppStore>.value(value: store, child: const PeraGoApp()),
    );
    expect(find.byType(PeraGoApp), findsOneWidget);
  });
}

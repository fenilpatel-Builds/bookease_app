import 'package:bookease_app/main.dart';
import 'package:bookease_app/services/app_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('BookEase app loads dashboard', (WidgetTester tester) async {
    final store = AppStore();
    await tester.pumpWidget(BookEaseApp(store: store));

    expect(find.text('BookEase'), findsOneWidget);
  });
}

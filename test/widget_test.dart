import 'package:flutter_test/flutter_test.dart';
import 'package:hopelearn/app.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const HopeLearnApp());
    expect(find.byType(HopeLearnApp), findsOneWidget);
  });
}

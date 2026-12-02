import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application/main.dart';

void main() {
  Future<void> tapKeys(WidgetTester tester, String keys) async {
    for (final key in keys.split(' ')) {
      await tester.tap(find.text(key));
      await tester.pump();
    }
  }

  testWidgets('calculates basic operations', (WidgetTester tester) async {
    await tester.pumpWidget(const CalculatorApp());

    await tapKeys(tester, '8 ÷ 2 =');

    expect(find.text('4'), findsOneWidget);
  });

  testWidgets('shows an error for division by zero and recovers', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CalculatorApp());

    await tapKeys(tester, '7 ÷ 0 =');
    expect(find.text('Error'), findsOneWidget);

    await tester.tap(find.text('2'));
    await tester.pump();
    expect(find.text('2'), findsOneWidget);
  });
}

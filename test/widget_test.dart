import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/main.dart';

void main() {
  testWidgets('NURA app loads splash screen', (WidgetTester tester) async {
    await tester.pumpWidget(const NuraApp());

    expect(find.text('NURA'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
  });
}

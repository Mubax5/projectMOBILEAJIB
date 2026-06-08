import 'package:ajib_mobile/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Splash screen shows app name', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('SIMDA AJIB'), findsOneWidget);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:ps_app_ci_edition/main.dart';

void main() {
  testWidgets('PS App CI Edition renders home shell', (WidgetTester tester) async {
    await tester.pumpWidget(const PsAppCiEdition());
    expect(find.text('PS App CI Edition'), findsOneWidget);
  });
}

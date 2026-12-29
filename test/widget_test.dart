import 'package:flutter_test/flutter_test.dart';
import 'package:ps_app_ci_edition/main.dart';

void main() {
  testWidgets('PS App CI Edition renders official 5-tab shell', (WidgetTester tester) async {
    await tester.pumpWidget(const PsAppCiEdition());
    expect(find.text('Play'), findsOneWidget);
    expect(find.text('Explore'), findsOneWidget);
    expect(find.text('PS Store'), findsOneWidget);
    expect(find.text('Library'), findsOneWidget);
    expect(find.text('Search'), findsOneWidget);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:ps_app_ci_edition/main.dart';
import 'package:ps_app_ci_edition/services/remote_app_launcher.dart';

void main() {
  testWidgets('PS App CI Edition renders official 5-tab shell',
      (WidgetTester tester) async {
    await tester.pumpWidget(const PsAppCiEdition());
    expect(find.text('Play'), findsOneWidget);
    expect(find.text('Explore'), findsOneWidget);
    expect(find.text('PS Store'), findsOneWidget);
    expect(find.text('Library'), findsOneWidget);
    expect(find.text('Search'), findsOneWidget);
  });

  test('Chiaki Base64 Account ID encodes 8-byte little-endian uint64', () {
    // 1 -> 01 00 00 00 00 00 00 00 -> AQAAAAAAAAA=
    expect(RemoteAppLauncher.computeChiakiAccountId('1'), 'AQAAAAAAAAA=');
    expect(RemoteAppLauncher.computeChiakiAccountId('invalid'), isNull);
  });
}

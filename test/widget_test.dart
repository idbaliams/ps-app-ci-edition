import 'package:flutter_test/flutter_test.dart';
import 'package:ps_app_ci_edition/main.dart';
import 'package:ps_app_ci_edition/services/console_discovery_service.dart';
import 'package:ps_app_ci_edition/services/remote_app_launcher.dart';

void main() {
  testWidgets('IvoryPlay CI renders localized 5-tab shell',
      (WidgetTester tester) async {
    await tester.pumpWidget(const IvoryPlayCiApp());
    await tester.pump();
    expect(find.text('Accueil'), findsOneWidget);
    expect(find.text('Guides'), findsOneWidget);
    expect(find.text('Prix CI'), findsOneWidget);
    expect(find.text('Biblio'), findsOneWidget);
    expect(find.text('Chercher'), findsOneWidget);
  });

  test('Chiaki Base64 Account ID encodes 8-byte little-endian uint64', () {
    expect(RemoteAppLauncher.computeChiakiAccountId('1'), 'AQAAAAAAAAA=');
    expect(RemoteAppLauncher.computeChiakiAccountId('invalid'), isNull);
  });

  test('DDP Wake credential parses <=8-char hex to decimal and rejects invalid', () {
    expect(ConsoleDiscoveryService.parseWakeCredential('1234abcd'), 0x1234abcd);
    expect(ConsoleDiscoveryService.parseWakeCredential('000000ff'), 255);
    expect(ConsoleDiscoveryService.parseWakeCredential(''), isNull);
    expect(ConsoleDiscoveryService.parseWakeCredential('123456789'), isNull);
    expect(ConsoleDiscoveryService.parseWakeCredential('zzzz1234'), isNull);
  });
}

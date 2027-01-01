import 'package:flutter_test/flutter_test.dart';
import 'package:tayy_ui/tayy_ui.dart';

import 'fakes.dart';

/// Screen 1: the PIN, and the new one at the first sign-in.
void main() {
  late RoundServer server;
  const tokens = {
    'accessToken': 'a1',
    'expiresInSeconds': 900,
    'refreshToken': 'r1',
  };

  setUp(() {
    server = RoundServer()
      ..on('POST', '/auth/logout', (_) => (204, null))
      ..on(
        'POST',
        '/auth/pin',
        (r) => RoundServer.body(r)['pin'] == '482913'
            ? (200, {'tokens': tokens, 'mustChangePin': false})
            : RoundServer.body(r)['pin'] == '730518'
            ? (200, {'tokens': tokens, 'mustChangePin': true})
            : (401, problem('credentials_invalid', 401)),
      );
  });

  Future<void> type(WidgetTester tester, String label, String text) =>
      tester.enterText(find.widgetWithText(TextField, label), text);

  testWidgets('a wrong PIN says so, the right one opens the round', (
    tester,
  ) async {
    await openApp(tester, server);
    await tester.tap(find.text('Se connecter'));
    await tester.pump();
    expect(find.text('Six chiffres'), findsOneWidget);

    await type(tester, 'Numéro de téléphone', '36 00 00 11');
    await type(tester, 'Code PIN', '111222');
    await tester.tap(find.text('Se connecter'));
    await tester.pumpAndSettle();
    expect(find.text('Numéro ou code PIN incorrect.'), findsOneWidget);

    await type(tester, 'Code PIN', '482913');
    await tester.tap(find.text('Se connecter'));
    await tester.pumpAndSettle();
    expect(find.text('Sidi Brahim'), findsOneWidget);
    expect(find.text('Prendre les sacs chez Mariem Ahmed'), findsOneWidget);
    expect(RoundServer.body(server.seen[2])['phone'], '+22236000011');
  });

  testWidgets('a PIN that was handed over must be changed first', (
    tester,
  ) async {
    server.on(
      'POST',
      '/auth/pin/change',
      (r) => RoundServer.body(r)['newPin'] == '123456'
          ? (422, problem('pin_too_simple', 422))
          : (204, null),
    );
    await openApp(tester, server);
    await type(tester, 'Numéro de téléphone', '36000011');
    await type(tester, 'Code PIN', '730518');
    await tester.tap(find.text('Se connecter'));
    await tester.pumpAndSettle();
    expect(find.text('Choisissez votre code PIN'), findsOneWidget);
    expect(find.text('Code actuel'), findsNothing); // just typed

    await type(tester, 'Nouveau code', '123456');
    await type(tester, 'Répétez le nouveau code', '654321');
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    expect(find.text('Les deux codes sont différents'), findsOneWidget);

    await type(tester, 'Répétez le nouveau code', '123456');
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    expect(find.textContaining('trop facile'), findsOneWidget);

    await type(tester, 'Nouveau code', '482913');
    await type(tester, 'Répétez le nouveau code', '482913');
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    expect(find.text('Sidi Brahim'), findsOneWidget);
    expect(
      RoundServer.body(
        server.seen.lastWhere((r) => r.path.endsWith('/change')),
      ),
      {'currentPin': '730518', 'newPin': '482913'},
    );
  });

  testWidgets('signing out waits until everything is sent', (tester) async {
    await openApp(tester, server, tokens: signedIn());
    server.offline = true;
    await tester.tap(find.text('Commencer l’arrêt suivant'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tournée'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mon profil'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Attendez l’envoi'), findsOneWidget);
    await tester.tap(find.text('Se déconnecter'));
    await tester.pumpAndSettle();
    expect(find.text('Se déconnecter'), findsOneWidget);

    server.offline = false;
    await tester.pump(const Duration(seconds: 15));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Se déconnecter'));
    await tester.pumpAndSettle();
    expect(find.text('Code PIN'), findsOneWidget);
  });
}

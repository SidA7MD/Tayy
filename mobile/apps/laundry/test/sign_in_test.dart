import 'package:flutter_test/flutter_test.dart';
import 'package:thiyabi_ui/thiyabi_ui.dart';

import 'fakes.dart';

/// Screen 1: the PIN of the laundry app, and the new one at the first sign-in.
void main() {
  testWidgets('a PIN that was handed over is changed, then the jobs open', (
    tester,
  ) async {
    final server = LaundryServer()
      ..on(
        'POST',
        '/auth/pin',
        (r) => LaundryServer.body(r)['pin'] == '730518'
            ? (
                200,
                {
                  'tokens': {
                    'accessToken': 'a1',
                    'expiresInSeconds': 900,
                    'refreshToken': 'r1',
                  },
                  'mustChangePin': true,
                },
              )
            : (401, problem('credentials_invalid', 401)),
      )
      ..on('POST', '/auth/pin/change', (_) => (204, null));
    Future<void> type(String label, String text) =>
        tester.enterText(find.byKey(ValueKey(label)), text);

    await openApp(tester, server);
    await type('Numéro de téléphone', '46 00 00 21');
    await type('Code PIN', '111222');
    await tester.tap(find.text('Se connecter'));
    await tester.pumpAndSettle();
    expect(find.text('Numéro ou code PIN incorrect.'), findsOneWidget);

    await type('Code PIN', '730518');
    await tester.tap(find.text('Se connecter'));
    await tester.pumpAndSettle();
    expect(server.last('pin')['app'], 'laundry');
    await type('Nouveau code', '482913');
    await type('Répétez le nouveau code', '482913');
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();

    expect(find.text('laverie En-Nour'), findsOneWidget);
    expect(server.last('change'), {'currentPin': '730518', 'newPin': '482913'});
  });
}

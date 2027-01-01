import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

/// Task 1.12: changing the setting on the server shows each screen at the next start.
void main() {
  late FakeServer server;
  setUp(() => server = FakeServer());

  testWidgets('a normal start opens the app', (tester) async {
    server.on('GET', '/public/config', (_) => (200, config()));

    await openApp(tester, server);

    expect(find.text('J’ai un compte'), findsOneWidget);
  });

  testWidgets(
    'maintenance shows the message of the server, in the chosen language',
    (tester) async {
      server.on(
        'GET',
        '/public/config',
        (_) => (
          200,
          config(
            maintenance: true,
            message: {'ar': 'نعود الساعة 10', 'fr': 'Retour à 10 h'},
          ),
        ),
      );

      await openApp(tester, server);
      expect(find.text('Thiyabi est en maintenance'), findsOneWidget);
      expect(find.text('Retour à 10 h'), findsOneWidget);

      await tester.tap(find.text('العربية'));
      await tester.pumpAndSettle();
      expect(find.text('تطبيق ثيابي في صيانة'), findsOneWidget);
      expect(find.text('نعود الساعة 10'), findsOneWidget);
    },
  );

  testWidgets('an app older than the minimum asks for an update', (
    tester,
  ) async {
    server.on(
      'GET',
      '/public/config',
      (_) => (
        200,
        config(
          minVersion: {
            'customer': {'android': '9.0.0'},
          },
        ),
      ),
    );

    await openApp(tester, server);

    expect(find.text('Mettez l’application à jour'), findsOneWidget);
    expect(find.text('Mettre à jour'), findsOneWidget);
  });

  testWidgets('a minimum for another app changes nothing', (tester) async {
    server.on(
      'GET',
      '/public/config',
      (_) => (
        200,
        config(
          minVersion: {
            'driver': {'android': '9.0.0'},
          },
        ),
      ),
    );

    await openApp(tester, server);

    expect(find.text('J’ai un compte'), findsOneWidget);
  });

  testWidgets(
    'without network the app says so, and retrying opens it once the network is back',
    (tester) async {
      server.on('GET', '/public/config', (_) => (200, config()));
      server.offline = true;

      await openApp(tester, server, language: 'ar');
      expect(find.text('لا يوجد اتصال'), findsOneWidget);

      server.offline = false;
      await tester.tap(find.text('إعادة المحاولة'));
      await tester.pumpAndSettle();
      expect(find.text('لدي حساب'), findsOneWidget);
    },
  );

  testWidgets('an unexpected error shows its reference to quote to support', (
    tester,
  ) async {
    server.on(
      'GET',
      '/public/config',
      (_) => (500, problem('internal_error', traceId: '4bf92f35')),
    );

    await openApp(tester, server);

    expect(find.text('Une erreur est survenue'), findsOneWidget);
    expect(find.text('Référence : 4bf92f35'), findsOneWidget);
  });
}

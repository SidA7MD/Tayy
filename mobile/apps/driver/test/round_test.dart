import 'package:flutter_test/flutter_test.dart';
import 'package:thiyabi_ui/thiyabi_ui.dart';

import 'fakes.dart';

/// The round and its stops, on a server that moves as the API does.
void main() {
  late RoundServer server;
  late Phone phone;
  late MemoryPreferences preferences;
  late DateTime now;

  setUp(() {
    server = RoundServer();
    phone = Phone();
    preferences = MemoryPreferences();
    now = DateTime.utc(2027, 1, 4, 16);
  });

  Future<void> open(WidgetTester tester, {String language = 'fr'}) => openApp(
    tester,
    server,
    language: language,
    tokens: signedIn(),
    preferences: preferences,
    phone: phone,
    clock: () => now,
  );
  Future<void> tap(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text).first);
    await tester.tap(find.text(text).first);
    await tester.pumpAndSettle();
  }

  /// The main button: it says where to go, or goes on with a stop that was started.
  Future<void> go(WidgetTester tester) async {
    await tester.tap(
      find.textContaining(RegExp('^(Aller |Continuer la mission)')),
    );
    await tester.pumpAndSettle();
  }

  Future<void> typeCode(WidgetTester tester, String code) async {
    await tester.enterText(find.byType(TextField).first, code);
    await tester.pumpAndSettle();
  }

  /// From the round to the customer's door.
  Future<void> arrive(WidgetTester tester) async {
    await go(tester);
    await tap(tester, 'Je suis arrivé');
  }

  Future<void> seal(WidgetTester tester) async {
    await tap(tester, '\u2066TY-2481-A\u2069');
    await tap(tester, '\u2066TY-2481-B\u2069');
  }

  Map<String, dynamic> last(String action) => RoundServer.body(
    server.seen.lastWhere((r) => r.path.endsWith('/$action')),
  );

  testWidgets('the round shows the numbers of the server', (tester) async {
    await open(tester);

    expect(find.text('Sidi Brahim'), findsOneWidget);
    expect(
      find.text('3'),
      findsWidgets,
    ); // three doors: two customers, one laundry
    expect(find.text('2\u00a0340'), findsOneWidget);
    expect(find.text('Mariem Ahmed'), findsOneWidget);
    expect(find.text('Aller chez Mariem Ahmed'), findsOneWidget);
    expect(find.text('Teyarett · 16h – 18h · 2 sacs'), findsOneWidget);
    expect(find.text('Teyarett · avant 19h · 1 sac'), findsOneWidget);
  });

  testWidgets('an order for another day is there at once, under its day', (
    tester,
  ) async {
    await open(tester);
    expect(find.text('Prochains jours'), findsNothing);

    server.coming = [RoundServer.comingDay('2027-01-06')];
    await open(tester);
    expect(find.text('Prochains jours'), findsOneWidget);
    expect(find.text('Mercredi 6 janvier'), findsOneWidget);
    expect(find.textContaining('Fatimetou Mint Sidi'), findsOneWidget);
    expect(find.textContaining('Al-Baraka'), findsOneWidget);

    // It opens before its day, with everything that is needed to call and to go.
    server.comingDetails();
    await tester.tap(find.textContaining('Fatimetou Mint Sidi'));
    await tester.pumpAndSettle();
    expect(
      find.text('Mercredi 6 janvier · \u2066TY-2484\u2069'),
      findsOneWidget,
    );
    expect(find.text('Îlot K, villa 214'), findsOneWidget);
    expect(find.text('Appeler le client'), findsOneWidget);
    expect(find.text('Appeler la laverie'), findsOneWidget);
  });

  testWidgets(
    'a mission of another day is done today when the customer agrees',
    (tester) async {
      for (final types in const [
        ['pickup', 'laundry_dropoff'],
        ['laundry_collect', 'delivery'],
      ]) {
        server = RoundServer();
        preferences = MemoryPreferences();
        server.coming = [RoundServer.comingDay('2027-01-06', types: types)];
        server.comingDetails();
        await tester.pumpWidget(const SizedBox());
        await open(tester);
        await tap(tester, 'Ouvrir la mission');
        await tap(tester, 'Le faire aujourd’hui');
        await tap(tester, 'Pas aujourd’hui');
        bool started() => server.seen.any((r) => r.path.endsWith('/c0/start'));
        expect(started(), isFalse);

        await tap(tester, 'Le faire aujourd’hui');
        await tap(tester, 'Oui, je pars maintenant');
        expect(started(), isTrue);
        // It is in the round of today, and he is on his way.
        expect(find.text('Je suis arrivé'), findsOneWidget);
      }
    },
  );

  testWidgets('off duty, a coming mission says what to do first', (
    tester,
  ) async {
    server.onDuty = false;
    server.coming = [RoundServer.comingDay('2027-01-06')];
    server.comingDetails();
    await open(tester);
    await tap(tester, 'Ouvrir la mission');
    expect(find.text('Le faire aujourd’hui'), findsNothing);
    await tap(tester, 'Passer en service');
    expect(find.text('Le faire aujourd’hui'), findsOneWidget);
  });

  testWidgets('a mission that dispatch adds is announced', (tester) async {
    await open(tester);
    server.coming = [RoundServer.comingDay('2027-01-06')];
    await tester.pump(const Duration(minutes: 1));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('1 nouvelle mission'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 1));
  });

  testWidgets('the evening is one trip: collect, one laundry visit, deliver', (
    tester,
  ) async {
    server.expected['s4'] = '2027-01-04T20:45:00Z';
    await open(tester);
    expect(find.text('Collecter chez les clients'), findsOneWidget);
    expect(find.text('Laverie En-Nour'), findsOneWidget);
    expect(find.text('À laisser : 1 commande · 2 sacs'), findsOneWidget);
    expect(find.text('À prendre : 1 commande · 1 sac'), findsOneWidget);
    expect(find.text('Livrer les clients'), findsOneWidget);
    expect(find.text('Teyarett · vers 20h45 · 1 sac'), findsOneWidget);

    await go(tester);
    expect(find.text('Ensuite'), findsOneWidget);
    expect(find.text('laverie En-Nour · Avenue principale'), findsOneWidget);
  });

  testWidgets('when everything is done, it says so and what comes next', (
    tester,
  ) async {
    server
      ..statuses['s1'] = 'done'
      ..statuses['s2'] = 'done'
      ..statuses['s3'] = 'done'
      ..statuses['s4'] = 'done'
      ..waiting = 1
      ..sentAt = '2027-01-04T18:00:00Z';
    await open(tester);

    expect(find.text('Vous avez tout terminé'), findsOneWidget);
    expect(
      find.text('1 nouvelle commande attend. Ce sera ici à 18h.'),
      findsOneWidget,
    );
    expect(find.text('Remettez l’argent au bureau'), findsOneWidget);
    expect(find.text('Mariem Ahmed'), findsNothing);
    await tap(tester, 'Collecter chez les clients');
    expect(find.text('Mariem Ahmed'), findsOneWidget);
  });

  testWidgets('at the laundry he leaves, then takes, with one code', (
    tester,
  ) async {
    server
      ..letters = ['A', 'B']
      ..notReady = [
        {'laundry': 'En-Nour', 'orderCode': 'TY-2500', 'bags': 1},
      ]
      ..statuses['s1'] = 'done';
    await open(tester);
    await go(tester);
    expect(find.text('Passer à la laverie En-Nour'), findsOneWidget);
    await tap(tester, 'Je suis arrivé');
    await seal(tester);
    await tap(tester, 'J’ai déposé les sacs');

    // The same visit: no way, no second arrival.
    expect(find.text('Pas encore prêt : \u2066TY-2500\u2069'), findsOneWidget);
    await tap(tester, '\u2066TY-2468-A\u2069');
    await typeCode(tester, '2037');
    await tap(tester, 'J’ai pris les sacs');

    expect(last('collect')['code'], '2037');
    expect(server.writes, [
      '/driver/stops/s2/start',
      '/driver/stops/s2/arrive',
      '/driver/stops/s2/dropoff',
      '/driver/stops/s3/collect',
    ]);
    expect(find.text('Aller chez Aïcha Mohamed'), findsOneWidget);
  });

  testWidgets('the language and the profile are one tap away', (tester) async {
    await open(tester);
    await tester.tap(find.byTooltip('العربية'));
    await tester.pumpAndSettle();
    expect(find.text('اذهب إلى Mariem Ahmed'), findsOneWidget);
    expect(preferences.saved, 'ar');
    await tap(tester, 'حسابي');
    expect(find.text('Moto'), findsOneWidget);
    expect(find.textContaining('من أصل'), findsOneWidget);
    await tap(tester, 'Français');
    expect(find.text('Se déconnecter'), findsOneWidget);
    await tap(tester, 'Tournée');
    expect(find.text('Aller chez Mariem Ahmed'), findsOneWidget);
  });

  testWidgets('in Arabic, as in the design', (tester) async {
    await open(tester, language: 'ar');

    expect(find.text('اذهب إلى Mariem Ahmed'), findsOneWidget);
    expect(find.text('في الخدمة'), findsOneWidget);
    expect(find.text('تيارت · 4 – 6 مساءً · كيسان'), findsOneWidget);
    expect(find.text('مغسلة En-Nour'), findsOneWidget);
  });

  testWidgets('off duty, nothing starts', (tester) async {
    await open(tester);
    await tap(tester, 'En service');
    expect(find.text('Hors service'), findsOneWidget);
    expect(find.text('Vous êtes hors service'), findsOneWidget);
    expect(find.text('Aller chez Mariem Ahmed'), findsNothing);

    expect(server.writes, isEmpty);

    await tap(tester, 'Passer en service');
    expect(find.text('En service'), findsOneWidget);
    expect(find.text('Aller chez Mariem Ahmed'), findsOneWidget);
  });

  testWidgets('a whole pickup: the way, the seals, one more bag, the code', (
    tester,
  ) async {
    await open(tester);
    await go(tester);
    expect(find.text('Porte bleue, sonnez deux fois'), findsOneWidget);
    await tap(tester, 'Ouvrir dans Google Maps');
    await tap(tester, 'Appeler le client');
    expect(phone.directions, ['18.1265,-15.9558']);
    expect(phone.calls, ['+22245000000']);

    await tap(tester, 'Je suis arrivé');
    await seal(tester);
    await tap(tester, '+ Un autre sac');
    await typeCode(tester, '4196');
    await tap(tester, 'Confirmer la collecte');
    expect(
      find.text('Confirmer la collecte'),
      findsOneWidget,
    ); // C is not sealed
    await tap(tester, '\u2066TY-2481-C\u2069');
    await tap(tester, 'Confirmer la collecte');

    expect(find.text('Aller à la laverie En-Nour'), findsOneWidget);
    expect(last('pickup')['bagLetters'], ['A', 'B', 'C']);
    expect(last('pickup')['code'], '4196');
    expect(server.writes, [
      '/driver/stops/s1/start',
      '/driver/stops/s1/arrive',
      '/driver/stops/s1/pickup',
    ]);
  });

  testWidgets('a wrong code is typed again at the door', (tester) async {
    final right = server.answers['POST /driver/stops/s1/pickup']!;
    server.on(
      'POST',
      '/driver/stops/s1/pickup',
      (r) => RoundServer.body(r)['code'] == '4196'
          ? right(r)
          : (422, problem('code_wrong', 422)),
    );
    await open(tester);
    await arrive(tester);
    await seal(tester);
    await typeCode(tester, '0000');
    await tap(tester, 'Confirmer la collecte');
    expect(find.textContaining('Code incorrect'), findsOneWidget);

    await typeCode(tester, '4196');
    await tap(tester, 'Confirmer la collecte');
    expect(find.text('Aller à la laverie En-Nour'), findsOneWidget);
    final keys = {
      for (final r in server.seen)
        if (r.path.endsWith('/pickup')) r.headers['Idempotency-Key'],
    };
    expect(keys, hasLength(2));
  });

  testWidgets('without a code, the reason goes instead', (tester) async {
    await open(tester);
    await arrive(tester);
    await seal(tester);
    await tap(tester, 'Pas de code ?');
    await tap(tester, 'Il refuse de le donner');
    await tap(tester, 'Confirmer la collecte');

    expect(last('pickup')['codeMissingReason'], 'refused');
    expect(last('pickup')['code'], isNull);
  });

  testWidgets(
    'three stops in airplane mode, the app closed, and every record right',
    (tester) async {
      await open(tester);
      server.offline = true;
      await arrive(tester);
      await seal(tester);
      await typeCode(tester, '4196');
      now = now.add(const Duration(minutes: 5));
      await tap(tester, 'Confirmer la collecte');
      expect(find.text('3 actions pas encore envoyées'), findsOneWidget);

      // The laundry: the seals of the pickup are known, though the server was never asked.
      await arrive(tester);
      await seal(tester);
      await tap(tester, 'J’ai déposé les sacs');

      // Closed and opened again, still without network.
      await open(tester);
      expect(find.text('6 actions pas encore envoyées'), findsOneWidget);
      await go(tester); // he is still at the laundry
      await tap(tester, '\u2066TY-2468-A\u2069');
      await typeCode(tester, '2037');
      await tap(tester, 'J’ai pris les sacs');
      expect(server.writes, isEmpty);

      server.offline = false;
      await tester.pump(const Duration(minutes: 5));
      await tester.pumpAndSettle();

      expect(server.writes, [
        for (final (stop, action) in const [
          ('s1', 'start'),
          ('s1', 'arrive'),
          ('s1', 'pickup'),
          ('s2', 'start'),
          ('s2', 'arrive'),
          ('s2', 'dropoff'),
          ('s3', 'collect'),
        ])
          '/driver/stops/$stop/$action',
      ]);
      expect(last('pickup')['occurredAt'], startsWith('2027-01-04T16:05'));
      expect(last('dropoff')['bagLetters'], ['A', 'B']);
      expect(find.textContaining('pas encore envoyée'), findsNothing);
      expect(find.text('Aller chez Aïcha Mohamed'), findsOneWidget);
    },
  );

  testWidgets('an order that changed meanwhile asks to call, and lets go', (
    tester,
  ) async {
    await open(tester);
    server.offline = true;
    await arrive(tester);
    await tap(tester, 'Tournée');
    server
      ..offline = false
      ..on(
        'POST',
        '/driver/stops/s1/start',
        (_) => (409, problem('invalid_transition', 409)),
      );
    await tester.pump(const Duration(minutes: 1));
    await tester.pumpAndSettle();

    expect(
      find.text('La commande \u2066TY-2481\u2069 est bloquée'),
      findsOneWidget,
    );
    await tap(tester, 'Appeler Thiyabi');
    expect(phone.calls, ['+22245000000']);
    await tap(tester, 'C’est réglé, retirer ce message');
    expect(find.textContaining('est bloquée'), findsNothing);
  });

  testWidgets('a delivery: the amount, cash, and what the driver holds', (
    tester,
  ) async {
    server.statuses
      ..['s1'] = 'done'
      ..['s2'] = 'handed_over'
      ..['s3'] = 'done'
      ..['s4'] = 'arrived';
    final deliver = server.answers['POST /driver/stops/s4/deliver']!;
    server.on('POST', '/driver/stops/s4/deliver', (r) {
      server.cash += 362;
      return deliver(r);
    });
    await open(tester);
    await go(tester);
    expect(find.text('362\u00a0MRU'), findsOneWidget);
    await tap(tester, 'Livré');
    expect(server.writes, isEmpty); // the bags are not handed over yet
    await tap(tester, 'J’ai remis les sacs au client');
    await tap(tester, 'Livré');

    expect(last('deliver')['method'], 'cash');
    expect(last('deliver')['amount'], 362);
    expect(find.text('2\u00a0702'), findsOneWidget);
  });

  testWidgets('a transfer asks for its reference', (tester) async {
    server.statuses
      ..['s1'] = 'done'
      ..['s2'] = 'handed_over'
      ..['s3'] = 'done'
      ..['s4'] = 'arrived';
    await open(tester);
    await go(tester);
    await tap(tester, 'Bankily');
    await tap(tester, 'J’ai remis les sacs au client');
    await tap(tester, 'Livré');
    expect(server.writes, isEmpty);
    await typeCode(tester, 'BK-77120');
    await tap(tester, 'Livré');

    expect(last('deliver')['method'], 'bankily');
    expect(last('deliver')['reference'], 'BK-77120');
    expect(find.text('2\u00a0340'), findsOneWidget);
  });

  testWidgets('nobody answers: after two calls and ten minutes', (
    tester,
  ) async {
    await open(tester);
    await arrive(tester);
    await tap(tester, 'Un problème avec le client');
    await tap(tester, 'Le client ne répond pas');
    expect(find.textContaining('Vos appels : 0'), findsOneWidget);
    await tap(tester, 'Appeler le client');
    await tap(tester, 'Appeler le client');
    now = now.add(const Duration(minutes: 11));
    await tester.pump(const Duration(seconds: 15));
    await tester.pumpAndSettle();
    await tap(tester, 'Le client ne répond pas');
    expect(find.textContaining('Thiyabi décide de la suite'), findsOneWidget);
    await tap(tester, 'Fermer cette mission');

    expect(last('fail')['reason'], 'no_answer');
    expect(find.text('Échoué'), findsOneWidget);
  });
}

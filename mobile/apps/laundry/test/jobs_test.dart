import 'package:flutter_test/flutter_test.dart';
import 'package:thiyabi_ui/thiyabi_ui.dart';

import 'fakes.dart';

/// A job from the driver's bags to the code he must hear, on a server that moves as the API does.
void main() {
  late LaundryServer server;
  late MemoryPreferences preferences;

  setUp(() {
    server = LaundryServer();
    preferences = MemoryPreferences();
  });

  Future<void> open(
    WidgetTester tester, {
    String language = 'fr',
    DateTime Function()? clock,
    List<String>? calls,
  }) => openApp(
    tester,
    server,
    language: language,
    tokens: signedIn(),
    preferences: preferences,
    clock: clock,
    calls: calls,
  );

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text).first);
    await tester.tap(find.text(text).first);
    await tester.pumpAndSettle();
  }

  Future<void> plus(WidgetTester tester, String name, int times) async {
    for (var i = 0; i < times; i++) {
      await tester.tap(find.byTooltip('Ajouter : $name'));
      await tester.pump();
    }
  }

  testWidgets('bags are received, counted and ready, with the code to say', (
    tester,
  ) async {
    await open(tester);
    expect(find.text('laverie En-Nour'), findsOneWidget);
    expect(find.text('Prêt demain avant 14h'), findsOneWidget);

    await tap(tester, 'J’ai reçu les sacs');
    await tap(tester, '\u2066TY-2481-A\u2069');
    expect(find.text('Cochez tous les sacs.'), findsOneWidget);
    await tap(tester, '\u2066TY-2481-B\u2069');
    await tap(tester, 'J’ai reçu les sacs');
    expect(server.last('receive')['bagLetters'], ['A', 'B']);

    await tap(tester, 'Compter les pièces');
    expect(find.text('Blanc séparé'), findsOneWidget);
    await plus(tester, 'Boubou', 4);
    await plus(tester, 'Melhfa', 5);
    // Ten shirts are typed.
    await tester.tap(find.text('0'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '10');
    await tap(tester, 'Enregistrer');
    expect(find.text('19 pièces'), findsOneWidget);
    expect(find.text('600\u00a0MRU'), findsOneWidget);
    await tap(tester, 'Commencer le lavage');
    expect(server.last('count')['items'], [
      {'categoryId': 'boubou', 'quantity': 4},
      {'categoryId': 'melhfa', 'quantity': 5},
      {'categoryId': 'other', 'quantity': 10},
    ]);

    await tap(tester, 'C’est prêt');
    await tap(tester, 'Pas encore');
    expect(server.writes, hasLength(2));
    await tap(tester, 'C’est prêt');
    await tap(
      tester,
      'Oui, tout est prêt',
    ); // not before they are counted again
    expect(server.writes, hasLength(2));
    await tap(tester, 'J’ai recompté : 19 pièces');
    await tap(tester, 'Oui, tout est prêt');
    expect(find.text('7 3 0 2'), findsOneWidget);
    expect(find.text('Lisez ce code au livreur'), findsOneWidget);
    // Its own page opened, with the whole way behind it.
    expect(find.text('Les étapes de cette commande'), findsOneWidget);
  });

  testWidgets('a count that was started survives a closed app', (tester) async {
    server.jobs['o1'] = LaundryServer.job('o1', 'TY-2481', state: 'to_count');
    await open(tester);
    await tap(tester, 'Compter les pièces');
    await plus(tester, 'Boubou', 3);
    await tester.pumpAndSettle();

    await open(tester);
    await tap(tester, 'Compter les pièces');
    expect(find.text('3 pièces'), findsOneWidget);
    expect(find.text('150\u00a0MRU'), findsOneWidget);
  });

  testWidgets('a count is corrected until the time is over', (tester) async {
    var now = DateTime.utc(2027, 1, 4, 16);
    server.jobs['o1'] = LaundryServer.job('o1', 'TY-2481', state: 'to_count');
    await open(tester, clock: () => now);
    await tap(tester, 'Compter les pièces');
    await plus(tester, 'Boubou', 2);
    await tap(tester, 'Commencer le lavage');

    await tester.tap(find.textContaining('Corriger le nombre'));
    await tester.pumpAndSettle();
    expect(find.text('2 pièces'), findsOneWidget);
    await tester.tap(find.byTooltip('Retirer : Boubou'));
    await tester.pump();
    await tap(tester, 'Enregistrer la correction');
    expect(server.jobs['o1']!['pieces'], 1);

    now = now.add(const Duration(minutes: 16));
    await tester.pump(const Duration(seconds: 30));
    await tester.pumpAndSettle();
    expect(find.textContaining('Corriger le nombre'), findsNothing);
  });

  testWidgets('a stain is reported, and Thiyabi can be called', (tester) async {
    final calls = <String>[];
    server.jobs['o1'] = LaundryServer.job('o1', 'TY-2481', state: 'to_count');
    server.on(
      'POST',
      '/laundry/jobs/o1/issues',
      (_) => (
        201,
        {
          'id': 'i1',
          'number': 118,
          'orderCode': 'TY-2481',
          'type': 'stain',
          'status': 'open',
          'resolution': null,
          'refundAmount': null,
          'createdAt': '2027-01-04T16:00:00Z',
        },
      ),
    );
    await open(tester, calls: calls);
    await tap(tester, 'Compter les pièces');
    await tap(tester, 'Un problème ? Prévenez Thiyabi');
    await tap(tester, 'Appeler Thiyabi');
    expect(calls, ['+22245000000']);
    await tap(tester, 'Une tache avant le lavage');
    await tap(tester, 'Envoyer à Thiyabi');

    expect(server.last('issues')['type'], 'stain');
    expect(server.last('issues')['description'], 'Une tache avant le lavage');
    expect(find.text('Thiyabi a reçu le problème.'), findsOneWidget);
    expect(
      find.text('Commencer le lavage'),
      findsOneWidget,
    ); // back to the count
  });

  testWidgets('an order on hold is not washed', (tester) async {
    server.jobs['o1'] = LaundryServer.job(
      'o1',
      'TY-2481',
      state: 'to_count',
      onHold: true,
    );
    await open(tester);
    expect(find.text('Suspendu'), findsOneWidget);
    expect(find.text('Compter les pièces'), findsNothing);
    expect(find.text('Appeler Thiyabi'), findsOneWidget);
  });

  testWidgets('without network the last jobs stay, and nothing is lost', (
    tester,
  ) async {
    await open(tester);
    server.offline = true;
    await open(tester);
    expect(find.text('\u2066TY-2481\u2069'), findsOneWidget);
    expect(
      find.text('Pas de connexion. Voici les derniers travaux connus.'),
      findsOneWidget,
    );

    await tap(tester, 'J’ai reçu les sacs');
    await tap(tester, '\u2066TY-2481-A\u2069');
    await tap(tester, '\u2066TY-2481-B\u2069');
    await tap(tester, 'J’ai reçu les sacs');
    expect(find.text('Pas de connexion internet.'), findsOneWidget);

    server.offline = false;
    await tap(tester, 'J’ai reçu les sacs');
    expect(find.text('Compter les pièces'), findsOneWidget);
  });

  testWidgets('bags still at the customer wait under their own title', (
    tester,
  ) async {
    server.jobs['o2'] = LaundryServer.job('o2', 'TY-2490', letters: const []);
    await open(tester);
    expect(find.text('En route vers vous'), findsOneWidget);
    expect(find.text('J’ai reçu les sacs'), findsOneWidget); // only TY-2481
  });

  testWidgets('new work is announced while the app is open', (tester) async {
    await open(tester);
    server.jobs['o2'] = LaundryServer.job('o2', 'TY-2490', letters: const []);
    await tester.pump(const Duration(seconds: 30));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('1 nouvelle commande'), findsOneWidget);

    server.jobs['o2'] = LaundryServer.job('o2', 'TY-2490');
    await tester.pump(const Duration(seconds: 30));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.textContaining('le livreur a les sacs'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 1));
  });

  testWidgets('every job opens, whatever its state', (tester) async {
    server.jobs['o2'] = LaundryServer.job('o2', 'TY-2490', letters: const []);
    await open(tester);
    await tap(tester, '\u2066TY-2490\u2069');
    expect(find.text('Détails de la commande'), findsOneWidget);
    expect(find.textContaining('Ils arrivent bientôt'), findsOneWidget);
    expect(find.text('50\u00a0MRU'), findsOneWidget); // a boubou
    expect(find.text('J’ai reçu les sacs'), findsNothing);
    await tester.tap(find.byTooltip('Travaux'));
    await tester.pumpAndSettle();

    // The whole work can be done from there.
    await tap(tester, '\u2066TY-2481\u2069');
    await tap(tester, 'J’ai reçu les sacs');
    await tap(tester, '\u2066TY-2481-A\u2069');
    await tap(tester, '\u2066TY-2481-B\u2069');
    await tap(tester, 'J’ai reçu les sacs');
    await tap(tester, 'Compter les pièces');
    await plus(tester, 'Boubou', 2);
    await tap(tester, 'Commencer le lavage');
    expect(find.text('Ce travail vous rapporte'), findsOneWidget);
    expect(find.text('100\u00a0MRU'), findsOneWidget);
    await tap(tester, 'C’est prêt');
    await tap(tester, 'J’ai recompté : 2 pièces');
    await tap(tester, 'Oui, tout est prêt');
    expect(find.text('7 3 0 2'), findsOneWidget);
  });

  testWidgets('tonight: what is left, how long, and one code for the driver', (
    tester,
  ) async {
    const tonight = '2027-01-04T19:30:00Z';
    server.warnAt = '2027-01-04T16:00:00Z';
    server.visitAt = '2027-01-04T20:00:00Z';
    server.jobs.clear();
    for (final (i, state) in ['washing', 'ready', 'ready'].indexed) {
      server.jobs['n$i'] = {
        ...LaundryServer.job('n$i', 'TY-250$i', state: state, dueAt: tonight),
        'pieces': 10,
        if (state == 'ready') 'collectionCode': '730$i',
      };
    }
    server.jobs['o2'] = LaundryServer.job('o2', 'TY-2490', letters: const []);
    await open(tester, clock: () => DateTime.utc(2027, 1, 4, 16, 10));

    expect(find.text('À finir avant 19h30'), findsOneWidget);
    expect(find.text('2 sur 3 prêts'), findsOneWidget);
    expect(find.text('Encore 3 h 20'), findsOneWidget);
    expect(find.text('Le livreur passe vers 20h.'), findsOneWidget);
    expect(
      find.text('Il prend : 3 commandes · Il laisse : 1 commande'),
      findsOneWidget,
    );
    expect(find.text('À finir aujourd’hui'), findsOneWidget);
    expect(find.text('7 3 0 1'), findsOneWidget);
    expect(find.text('7 3 0 2'), findsNothing);
  });

  testWidgets('everything the driver brings is received on one page', (
    tester,
  ) async {
    server.jobs['o2'] = LaundryServer.job('o2', 'TY-2490', letters: ['A']);
    for (final id in ['o1', 'o2']) {
      server.on(
        'POST',
        '/laundry/jobs/$id/receive',
        (_) =>
            (200, server.jobs[id] = {...server.jobs[id]!, 'state': 'to_count'}),
      );
    }
    await open(tester);
    await tap(tester, 'Tout recevoir : 2 commandes');
    await tap(tester, '\u2066TY-2481-A\u2069');
    await tap(tester, 'J’ai reçu les sacs'); // half an order is not received
    expect(server.writes, isEmpty);
    await tap(tester, '\u2066TY-2481-B\u2069');
    await tap(tester, '\u2066TY-2490-A\u2069');
    await tap(tester, 'J’ai reçu les sacs');

    expect(server.writes, [
      '/laundry/jobs/o1/receive',
      '/laundry/jobs/o2/receive',
    ]);
    expect(find.text('Compter les pièces'), findsNWidgets(2));
  });

  testWidgets('in Arabic, as in the design', (tester) async {
    server.jobs['o1'] = LaundryServer.job('o1', 'TY-2481', state: 'to_count');
    await open(tester, language: 'ar');
    expect(find.text('مغسلة النور'), findsOneWidget);
    expect(find.text('جديد'), findsOneWidget);
    expect(find.text('كيسان'), findsOneWidget);
    expect(find.text('جاهز غداً قبل 2 ظهراً'), findsOneWidget);
    await tap(tester, 'عدّ القطع');
    expect(find.text('ابدأ الغسيل'), findsOneWidget);
    expect(find.text('البياض وحده'), findsOneWidget);
  });

  testWidgets('the laundry pauses new orders and signs out', (tester) async {
    await open(tester);
    await tap(tester, 'Laverie');
    expect(find.textContaining('86 / 150'), findsOneWidget);
    await tap(tester, 'En pause');
    expect(server.accepting, isFalse);
    await tap(tester, 'Travaux');
    expect(
      find.textContaining('ne recevez plus de nouvelles commandes'),
      findsOneWidget,
    );

    await tap(tester, 'Laverie');
    await tap(tester, 'Se déconnecter');
    expect(find.text('Code PIN'), findsOneWidget);
    expect(preferences.jobs, isNull);
  });
}

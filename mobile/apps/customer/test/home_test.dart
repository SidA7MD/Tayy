import 'package:flutter_test/flutter_test.dart';
import 'package:thiyabi_api/session/session.dart';

import 'fakes.dart';

/// Tasks 2.6 and 2.9: the home screen, the orders, one order, and cancelling it.
void main() {
  late FakeServer server;

  const window = {
    'id': 's1',
    'from': '2026-12-31T16:00:00Z',
    'to': '2026-12-31T18:00:00Z',
    'state': 'open',
    'returnBy': '2027-01-01T19:00:00Z',
  };
  const summary = {
    'id': 'o1',
    'code': 'TY-2482',
    'status': 'placed',
    'bags': 2,
    'pieces': 19,
    'total': 638,
    'placedAt': '2026-12-31T10:00:00Z',
    'returnBy': '2027-01-01T19:00:00Z',
  };
  Map<String, Object?> order({
    String status = 'placed',
    List<String> actions = const ['cancel'],
  }) => {
    'id': 'o1',
    'code': 'TY-2482',
    'status': status,
    'onHold': false,
    'bags': 2,
    'separateWhites': false,
    'lightStarch': false,
    'pickup': window,
    'returnBy': '2027-01-01T19:00:00Z',
    'address': {
      'id': 'a1',
      'kind': 'home',
      'label': 'Maison',
      'zone': {
        'id': 'z1',
        'code': 'teyarett',
        'name': {'ar': 'تيارت', 'fr': 'Teyarett'},
        'isOpen': true,
      },
      'line': 'Teyarett, îlot B',
      'driverNote': 'Porte bleue',
      'location': {'lat': 18.1265, 'lng': -15.9558},
      'isDefault': true,
    },
    'price': {
      'kind': 'estimate',
      'lines': [
        {
          'category': {'ar': 'دراعة', 'fr': 'Boubou'},
          'quantity': 4,
          'unitPrice': 52,
          'amount': 208,
        },
      ],
      'pieces': 19,
      'itemsTotal': 638,
      'deliveryFee': 0,
      'discount': 0,
      'adjustment': 0,
      'total': 638,
    },
    'timeline': [
      for (final (i, step) in const [
        'picked_up',
        'counted',
        'washing',
        'ready',
        'delivered',
      ].indexed)
        {
          'step': step,
          'state': i == 0 ? 'current' : 'next',
          'at': null,
          'expectedBy': null,
        },
    ],
    'pickupCode': status == 'placed' ? '4196' : null,
    'paymentMethod': 'cash',
    'paymentStatus': 'unpaid',
    'actions': actions,
    'placedAt': '2026-12-31T10:00:00Z',
    'deliveredAt': null,
  };

  MemoryTokens signedIn() =>
      MemoryTokens()..tokens = const StoredTokens(access: 'a', refresh: 'r');

  setUp(() {
    server = FakeServer()
      ..on('GET', '/public/config', (_) => (200, config()))
      ..on(
        'GET',
        '/customer/home',
        (_) => (200, home(nextSlot: window, activeOrders: [summary])),
      )
      ..on('GET', '/customer/orders/o1', (_) => (200, order()));
  });

  testWidgets('home shows the open order, the next window and the prices', (
    tester,
  ) async {
    await openApp(tester, server, tokens: signedIn());

    expect(find.text('Bonjour, Mariem'), findsOneWidget);
    expect(find.text('2 sacs · 19 pièces'), findsOneWidget);
    expect(find.textContaining('demain avant 19h'), findsOneWidget);
    expect(find.text('Réservée'), findsOneWidget);
    expect(find.text('Aujourd’hui, de 16h à 18h'), findsOneWidget);
    expect(find.text('Boubou'), findsOneWidget);
    expect(find.text('52\u00a0MRU'), findsOneWidget);
  });

  testWidgets('home speaks Arabic as in the designs', (tester) async {
    await openApp(tester, server, language: 'ar', tokens: signedIn());

    expect(find.text('اليوم، من 4 إلى 6 مساءً'), findsOneWidget);
    expect(find.text('كيسان · 19 قطعة'), findsOneWidget);
    expect(find.textContaining('غداً قبل 7 مساءً'), findsOneWidget);
  });

  testWidgets('the evening greeting starts at noon', (tester) async {
    await openApp(
      tester,
      server,
      tokens: signedIn(),
      now: DateTime.utc(2026, 12, 31, 12),
    );

    expect(find.text('Bonsoir, Mariem'), findsOneWidget);
  });

  testWidgets('the orders tab groups by month and loads the next page', (
    tester,
  ) async {
    Map<String, Object?> old(String code, String placedAt) => {
      ...summary,
      'id': code,
      'code': code,
      'status': 'delivered',
      'placedAt': placedAt,
    };
    server.on(
      'GET',
      '/customer/orders',
      (request) => request.queryParameters['cursor'] == '2400'
          ? (
              200,
              {
                'items': [old('TY-2300', '2026-11-24T10:00:00Z')],
                'nextCursor': null,
              },
            )
          : (
              200,
              {
                'items': [summary, old('TY-2400', '2026-12-18T10:00:00Z')],
                'nextCursor': '2400',
              },
            ),
    );
    await openApp(tester, server, tokens: signedIn());
    await tester.tap(find.text('Commandes'));
    await tester.pumpAndSettle();

    expect(find.text('En cours'), findsOneWidget);
    expect(find.text('Décembre'), findsOneWidget);
    expect(find.textContaining('18 décembre'), findsOneWidget);
    expect(find.text('Novembre'), findsNothing);

    await tester.ensureVisible(find.text('Afficher plus'));
    await tester.tap(find.text('Afficher plus'));
    await tester.pumpAndSettle();

    expect(find.text('Novembre'), findsOneWidget);
    expect(find.text('Afficher plus'), findsNothing);
  });

  testWidgets('an order being washed shows its stages', (tester) async {
    server.on(
      'GET',
      '/customer/orders/o1',
      (_) => (200, order(status: 'washing', actions: const [])),
    );
    await openApp(tester, server, tokens: signedIn());
    await tester.tap(find.textContaining('TY-2482'));
    await tester.pumpAndSettle();

    expect(find.text('Vos vêtements sont au lavage'), findsOneWidget);
    expect(find.text('Retour demain avant 19h'), findsOneWidget);
    expect(find.text('Lavage'), findsOneWidget);
    expect(find.text('Annuler la commande'), findsNothing);
  });

  testWidgets('when home cannot load, it offers to try again', (tester) async {
    var down = true;
    server.on(
      'GET',
      '/customer/home',
      (_) => down ? (500, problem('internal_error')) : (200, home()),
    );
    await openApp(tester, server, tokens: signedIn());
    expect(find.text('Une erreur est survenue'), findsOneWidget);

    down = false;
    await tester.tap(find.text('Réessayer'));
    await tester.pumpAndSettle();

    expect(
      find.text('Aucun créneau disponible pour le moment'),
      findsOneWidget,
    );
  });

  testWidgets('an order shows its code, price and address', (tester) async {
    await openApp(tester, server, tokens: signedIn());
    await tester.tap(find.textContaining('TY-2482'));
    await tester.pumpAndSettle();

    expect(find.textContaining('4196'), findsOneWidget);
    expect(find.text('638\u00a0MRU'), findsOneWidget);
    expect(find.textContaining('Teyarett, îlot B'), findsOneWidget);
  });

  testWidgets('cancelling asks why, sends a key, and shows the answer', (
    tester,
  ) async {
    server.on(
      'POST',
      '/customer/orders/o1/cancel',
      (_) => (200, order(status: 'cancelled', actions: const [])),
    );
    await openApp(tester, server, tokens: signedIn());
    await tester.tap(find.textContaining('TY-2482'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Annuler la commande'));
    await tester.tap(find.text('Annuler la commande'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('J’ai changé d’avis'));
    await tester.pumpAndSettle();

    final sent = server.seen.singleWhere((r) => r.path.endsWith('/cancel'));
    expect(sent.headers['Idempotency-Key'], isNotEmpty);
    expect(find.text('Commande annulée'), findsOneWidget);
    expect(find.text('Annuler la commande'), findsNothing);
  });

  testWidgets('too late to cancel: the refusal is said in words', (
    tester,
  ) async {
    server.on(
      'POST',
      '/customer/orders/o1/cancel',
      (_) => (409, problem('order_locked')),
    );
    await openApp(tester, server, tokens: signedIn());
    await tester.tap(find.textContaining('TY-2482'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Annuler la commande'));
    await tester.tap(find.text('Annuler la commande'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Autre raison'));
    await tester.pumpAndSettle();

    expect(find.textContaining('trop tard'), findsOneWidget);
  });

  testWidgets('the pickup moves to another window from the order', (
    tester,
  ) async {
    var full = true;
    Map<String, Object?> at18() => {
      ...window,
      'id': 's2',
      'from': '2026-12-31T18:00:00Z',
      'to': '2026-12-31T20:00:00Z',
    };
    server
      ..on(
        'GET',
        '/customer/orders/o1',
        (_) => (
          200,
          order(actions: const ['cancel', 'change_slot', 'change_address']),
        ),
      )
      ..on(
        'GET',
        '/customer/slots',
        (_) => (
          200,
          [
            {
              'day': '2026-12-31',
              'slots': [window, at18()],
            },
          ],
        ),
      )
      ..on(
        'PATCH',
        '/customer/orders/o1',
        (_) => full
            ? (409, problem('slot_full'))
            : (200, {...order(), 'pickup': at18()}),
      );
    await openApp(tester, server, tokens: signedIn());
    await tester.tap(find.textContaining('TY-2482'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Collecte'));
    await tester.tap(find.text('Collecte'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('De 18h à 20h'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Choisir ce créneau'));
    await tester.pumpAndSettle();
    expect(find.textContaining('vient d’être complété'), findsOneWidget);

    full = false;
    await tester.tap(find.text('De 18h à 20h'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Choisir ce créneau'));
    await tester.pumpAndSettle();

    expect(find.text('Aujourd’hui, de 18h à 20h'), findsOneWidget);
    expect(find.text('Choisir ce créneau'), findsNothing);
  });

  testWidgets('an open order follows the work, and help is one tap away', (
    tester,
  ) async {
    var status = 'placed';
    server.on(
      'GET',
      '/customer/orders/o1',
      (_) => (200, order(status: status)),
    );
    await openApp(tester, server, tokens: signedIn());
    await tester.tap(find.text('2 sacs · 19 pièces'));
    await tester.pumpAndSettle();
    expect(find.text('4196'), findsOneWidget);
    await tester.ensureVisible(find.text('Besoin d’aide ?'));
    expect(find.textContaining('WhatsApp'), findsOneWidget);

    status = 'picked_up';
    await tester.pump(const Duration(seconds: 30));
    await tester.pumpAndSettle();
    expect(find.text('4196'), findsNothing); // the bags have left
  });
}

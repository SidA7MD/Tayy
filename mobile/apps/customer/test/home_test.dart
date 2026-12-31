import 'package:flutter_test/flutter_test.dart';
import 'package:tayy_api/session/session.dart';

import 'fakes.dart';

/// Tasks 2.6 and 2.9: the home screen, one order, and cancelling it.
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

    expect(find.textContaining('TY-2482'), findsOneWidget);
    expect(find.text('Réservée'), findsOneWidget);
    expect(find.textContaining('2 sacs'), findsOneWidget);
    expect(find.textContaining('de 16:00 à 18:00'), findsOneWidget);
    expect(find.text('Boubou'), findsOneWidget);
    expect(find.text('52\u00a0MRU'), findsOneWidget);
  });

  testWidgets('home speaks Arabic, with its own plural for two bags', (
    tester,
  ) async {
    await openApp(tester, server, language: 'ar', tokens: signedIn());

    expect(find.text('تم الحجز'), findsOneWidget);
    expect(find.textContaining('كيسان'), findsOneWidget);
    expect(find.text('دراعة'), findsOneWidget);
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
    expect(find.text('Teyarett, îlot B'), findsOneWidget);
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
    expect(find.text('Annulée'), findsOneWidget);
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
}

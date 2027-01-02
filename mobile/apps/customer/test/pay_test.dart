import 'package:flutter_test/flutter_test.dart';
import 'package:thiyabi_api/session/session.dart';
import 'package:thiyabi_ui/thiyabi_ui.dart';

import 'fakes.dart';

/// Paying with Bankily: yes, no, and the long silence in which nobody must pay twice.
void main() {
  late FakeServer server;
  late String paymentStatus;
  late List<String> actions;

  const window = {
    'id': 's1',
    'from': '2026-12-31T16:00:00Z',
    'to': '2026-12-31T18:00:00Z',
    'state': 'past',
    'returnBy': '2027-01-01T19:00:00Z',
  };
  Map<String, Object?> order() => {
    'id': 'o1',
    'code': 'TY-2482',
    'status': 'ready',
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
      'driverNote': null,
      'location': {'lat': 18.1265, 'lng': -15.9558},
      'isDefault': true,
    },
    'price': {
      'kind': 'final',
      'lines': <Object?>[],
      'pieces': 19,
      'itemsTotal': 638,
      'deliveryFee': 0,
      'discount': 0,
      'adjustment': 0,
      'total': 638,
    },
    'timeline': <Object?>[],
    'pickupCode': null,
    'paymentMethod': 'cash',
    'paymentStatus': paymentStatus,
    'actions': actions,
    'placedAt': '2026-12-31T10:00:00Z',
    'deliveredAt': null,
    'arrival': null,
  };
  Map<String, Object?> payment(String status) => {
    'id': 'p1',
    'method': 'bankily',
    'amount': 638,
    'status': status,
    'reference': null,
    'failureCode': status == 'failed' ? 'refused' : null,
    'createdAt': '2026-12-31T10:00:00Z',
  };

  setUp(() {
    paymentStatus = 'unpaid';
    actions = ['pay_bankily'];
    server = FakeServer()
      ..on('GET', '/public/config', (_) => (200, config()))
      ..on('GET', '/customer/orders/o1', (_) => (200, order()))
      ..on(
        'GET',
        '/customer/orders',
        (_) => (
          200,
          {
            'items': [
              {
                'id': 'o1',
                'code': 'TY-2482',
                'status': 'ready',
                'bags': 2,
                'pieces': 19,
                'total': 638,
                'placedAt': '2026-12-31T10:00:00Z',
                'returnBy': '2027-01-01T19:00:00Z',
                'arrival': null,
              },
            ],
            'nextCursor': null,
          },
        ),
      )
      ..on(
        'GET',
        '/customer/home',
        (_) => (500, {'code': 'internal_error', 'status': 500}),
      );
  });

  /// From the list to the form, filled in.
  Future<void> fill(WidgetTester tester) async {
    await openApp(
      tester,
      server,
      tokens: MemoryTokens()
        ..tokens = const StoredTokens(access: 'a', refresh: 'r'),
    );
    await tester.tap(find.text('Commandes').last);
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('TY-2482').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Payer avec Bankily'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '45 00 00 00');
    await tester.enterText(find.byType(TextField).last, '4821');
  }

  Future<void> send(WidgetTester tester) async {
    await tester.tap(find.text('Payer 638\u00a0MRU'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
  }

  testWidgets('a clear yes', (tester) async {
    server.on('POST', '/customer/orders/o1/payments/bankily', (_) {
      paymentStatus = 'paid';
      actions = [];
      return (201, payment('confirmed'));
    });
    await fill(tester);
    await send(tester);
    await tester.pumpAndSettle();

    expect(find.text('C’est payé'), findsOneWidget);
    await tester.tap(find.text('Voir la commande'));
    await tester.pumpAndSettle();
    expect(find.text('Payé'), findsOneWidget);
    expect(find.text('Payer avec Bankily'), findsNothing);
  });

  testWidgets('a wrong code is said before anything is sent', (tester) async {
    await fill(tester);
    await tester.enterText(find.byType(TextField).last, '12');
    await send(tester);
    expect(find.text('De 4 à 8 chiffres'), findsOneWidget);
    expect(server.seen.where((r) => r.method == 'POST'), isEmpty);
  });

  testWidgets('a refusal says that nothing was taken, and lets try again', (
    tester,
  ) async {
    server.on(
      'POST',
      '/customer/orders/o1/payments/bankily',
      (_) => (201, payment('failed')),
    );
    await fill(tester);
    await send(tester);
    await tester.pumpAndSettle();
    expect(find.textContaining('Bankily a refusé'), findsOneWidget);
    expect(find.text('Payer 638\u00a0MRU'), findsOneWidget);
    expect(find.text('4821'), findsNothing); // a passcode works once
  });

  testWidgets('without a clear answer it is followed, never paid again', (
    tester,
  ) async {
    var asked = 0;
    server
      ..on(
        'POST',
        '/customer/orders/o1/payments/bankily',
        (_) => (201, payment('pending')),
      )
      ..on('GET', '/customer/payments/p1', (_) {
        asked++;
        return (200, payment(asked < 2 ? 'pending' : 'confirmed'));
      });
    await fill(tester);
    await send(tester);
    expect(find.text('Vérification en cours'), findsOneWidget);
    expect(find.text('Payer 638\u00a0MRU'), findsNothing);

    await tester.pump(const Duration(seconds: 3));
    await tester.pump();
    expect(find.text('Vérification en cours'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('C’est payé'), findsOneWidget);
    expect(server.seen.where((r) => r.method == 'POST'), hasLength(1));
  });

  testWidgets('a lost answer is asked for again with the same key', (
    tester,
  ) async {
    server.on(
      'POST',
      '/customer/orders/o1/payments/bankily',
      (_) => server.seen.where((r) => r.method == 'POST').length == 1
          ? (409, {'code': 'work_in_progress', 'status': 409})
          : (201, payment('confirmed')),
    );
    await fill(tester);
    await send(tester);
    expect(find.text('Vérification en cours'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('C’est payé'), findsOneWidget);
    final keys = server.seen
        .where((r) => r.method == 'POST')
        .map((r) => r.headers['Idempotency-Key'])
        .toSet();
    expect(keys, hasLength(1));
  });
}

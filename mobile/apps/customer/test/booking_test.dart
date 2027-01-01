import 'dart:convert';

import 'package:customer/features/booking/booking_draft.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thiyabi_api/session/session.dart';
import 'package:thiyabi_api/thiyabi_api.dart';
import 'package:thiyabi_ui/thiyabi_ui.dart';

import 'fakes.dart';

/// Task 2.7: a pickup booked in four steps, and nothing lost on the way.
void main() {
  late FakeServer server;
  late MemoryPreferences preferences;

  Map<String, Object?> window(
    String id,
    int from, {
    String state = 'open',
    int day = 31,
  }) => {
    'id': id,
    'from': '2026-12-${day}T$from:00:00Z',
    'to': '2026-12-${day}T${from + 2}:00:00Z',
    'state': state,
    'returnBy': '2027-01-01T19:00:00Z',
  };

  const address = {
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
  };
  final office = {
    ...address,
    'id': 'a2',
    'kind': 'work',
    'label': 'Bureau',
    'driverNote': null,
    'isDefault': false,
  };
  const price = {
    'kind': 'estimate',
    'lines': [
      {
        'category': {'ar': 'دراعة', 'fr': 'Boubou'},
        'quantity': 1,
        'unitPrice': 52,
        'amount': 52,
      },
    ],
    'pieces': 1,
    'itemsTotal': 52,
    'deliveryFee': 0,
    'discount': 0,
    'adjustment': 0,
    'total': 52,
  };
  final order = {
    'id': 'o9',
    'code': 'TY-2490',
    'status': 'placed',
    'onHold': false,
    'bags': 2,
    'separateWhites': true,
    'lightStarch': false,
    'pickup': window('s2', 16),
    'returnBy': '2027-01-01T19:00:00Z',
    'address': address,
    'price': price,
    'timeline': <Object>[],
    'pickupCode': '4196',
    'paymentMethod': 'cash',
    'paymentStatus': 'unpaid',
    'actions': ['cancel'],
    'placedAt': '2026-12-31T10:00:00Z',
    'deliveredAt': null,
  };

  MemoryTokens signedIn() =>
      MemoryTokens()..tokens = const StoredTokens(access: 'a', refresh: 'r');

  Map<String, dynamic> bodyOf(RequestOptions request) =>
      (request.data is String
              ? jsonDecode(request.data as String)
              : request.data)
          as Map<String, dynamic>;

  List<RequestOptions> sentOrders() => server.seen
      .where((r) => r.method == 'POST' && r.path.endsWith('/customer/orders'))
      .toList();

  setUp(() {
    preferences = MemoryPreferences();
    server = FakeServer()
      ..on('GET', '/public/config', (_) => (200, config()))
      ..on(
        'GET',
        '/customer/home',
        (_) => (200, home(nextSlot: window('s2', 16))),
      )
      ..on('POST', '/customer/quotes', (_) => (200, price))
      ..on('GET', '/customer/addresses', (_) => (200, [address, office]))
      ..on(
        'GET',
        '/customer/slots',
        (_) => (
          200,
          [
            {
              'day': '2026-12-31',
              'slots': [
                window('s1', 14, state: 'full'),
                window('s2', 16),
                window('s3', 18),
              ],
            },
            {'day': '2027-01-01', 'slots': <Object>[]},
          ],
        ),
      )
      ..on('POST', '/customer/orders', (_) => (201, order));
  });

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400)); // the quote waits
    await tester.pumpAndSettle();
  }

  Future<void> start(WidgetTester tester, {String language = 'fr'}) async {
    await openApp(
      tester,
      server,
      language: language,
      tokens: signedIn(),
      preferences: preferences,
    );
    await tap(
      tester,
      find.text(language == 'fr' ? 'Demander une collecte' : 'اطلب الاستلام'),
    );
  }

  /// From the bags to the review: two bags, whites apart, one boubou, 16 to 18, at home.
  Future<void> toReview(WidgetTester tester) async {
    await tap(tester, find.byTooltip('Ajouter : sacs'));
    await tap(tester, find.text('Blanc à part'));
    await tap(tester, find.byTooltip('Ajouter : Boubou'));
    expect(find.text('52\u00a0MRU'), findsNWidgets(2)); // a piece, the total
    await tap(tester, find.text('Continuer'));
    await tap(tester, find.text('De 16h à 18h'));
    await tap(tester, find.text('Continuer'));
    await tap(tester, find.text('Choisir cette adresse'));
  }

  testWidgets('four steps make an order, with everything that was chosen', (
    tester,
  ) async {
    await start(tester);
    expect(find.text('Étape 1 sur 4'), findsOneWidget);
    await toReview(tester);

    expect(find.text('Vérifiez votre commande'), findsOneWidget);
    expect(find.text('Aujourd’hui, de 16h à 18h'), findsOneWidget);
    expect(find.text('2 sacs · 1 pièce'), findsOneWidget);
    expect(find.text('Blanc à part'), findsOneWidget);
    await tap(tester, find.text('Confirmer la commande'));

    expect(find.text('Collecte réservée'), findsOneWidget);
    expect(find.textContaining('TY-2490'), findsOneWidget);
    final sent = sentOrders().single;
    expect(sent.headers['Idempotency-Key'], isNotEmpty);
    expect(bodyOf(sent), {
      'slotId': 's2',
      'addressId': 'a1',
      'bags': 2,
      'estimate': [
        {'categoryId': 'boubou', 'quantity': 1},
      ],
      'separateWhites': true,
      'lightStarch': false,
      'paymentMethod': 'cash',
    });
    expect(preferences.draft, isNull);
  });

  testWidgets('a full window is grey, says why, and cannot be chosen', (
    tester,
  ) async {
    await start(tester);
    await tap(tester, find.text('Continuer'));

    expect(find.text('Complet'), findsOneWidget);
    await tap(tester, find.text('De 14h à 16h'));
    expect(find.text('Retour de vos vêtements'), findsNothing);

    await tap(tester, find.text('De 18h à 20h'));
    expect(find.text('Demain avant 19h'), findsOneWidget);
  });

  testWidgets('closing the app and coming back opens the same step', (
    tester,
  ) async {
    await start(tester);
    await tap(tester, find.byTooltip('Ajouter : sacs'));
    await tap(tester, find.text('Continuer'));
    await tap(tester, find.text('De 16h à 18h'));
    await tap(tester, find.text('Continuer'));
    await tester.pumpWidget(const SizedBox());

    await start(tester);

    expect(find.text('Étape 3 sur 4'), findsOneWidget);
    await tap(tester, find.text('Choisir cette adresse'));
    expect(find.text('2 sacs'), findsOneWidget);
  });

  testWidgets('when the window filled up, only the window is asked again', (
    tester,
  ) async {
    var full = true;
    server.on(
      'POST',
      '/customer/orders',
      (_) => full ? (409, problem('slot_full')) : (201, order),
    );
    await start(tester);
    await toReview(tester);
    await tap(tester, find.text('Confirmer la commande'));

    expect(find.text('Étape 2 sur 4'), findsOneWidget);
    expect(find.textContaining('vient d’être complété'), findsOneWidget);
    full = false;
    await tap(tester, find.text('De 18h à 20h'));
    await tap(tester, find.text('Continuer'));

    expect(find.text('Étape 4 sur 4'), findsOneWidget);
    await tap(tester, find.text('Confirmer la commande'));
    expect(find.text('Collecte réservée'), findsOneWidget);
    expect(bodyOf(sentOrders().last)['slotId'], 's3');
  });

  testWidgets('without network the same order is sent again with its key', (
    tester,
  ) async {
    await start(tester);
    await toReview(tester);
    server.offline = true;
    await tap(tester, find.text('Confirmer la commande'));
    expect(find.textContaining('Pas de connexion'), findsOneWidget);

    server.offline = false;
    await tap(tester, find.text('Confirmer la commande'));

    expect(find.text('Collecte réservée'), findsOneWidget);
    final keys = sentOrders().map((r) => r.headers['Idempotency-Key']).toSet();
    expect(sentOrders(), hasLength(2));
    expect(keys, hasLength(1));
  });

  testWidgets('changing one line of the review comes straight back', (
    tester,
  ) async {
    await start(tester);
    await toReview(tester);
    await tap(tester, find.text('Maison'));
    await tap(tester, find.text('Bureau'));
    await tester.enterText(find.byType(TextField), 'Deuxième étage');
    await tap(tester, find.text('Choisir cette adresse'));

    expect(find.text('Étape 4 sur 4'), findsOneWidget);
    await tap(tester, find.text('Paiement au retour'));
    await tap(tester, find.text('Par Bankily'));
    await tap(tester, find.text('Confirmer la commande'));

    final body = bodyOf(sentOrders().single);
    expect(body['addressId'], 'a2');
    expect(body['driverNote'], 'Deuxième étage');
    expect(body['paymentMethod'], 'bankily');
  });

  testWidgets('the way back goes one step back, then home', (tester) async {
    await start(tester);
    await tap(tester, find.text('Continuer'));
    await tap(tester, find.byTooltip('Retour'));
    expect(find.text('Étape 1 sur 4'), findsOneWidget);

    await tap(tester, find.byTooltip('Retour'));
    expect(find.text('Bonjour, Mariem'), findsOneWidget);
  });

  testWidgets('booking speaks Arabic as in the designs', (tester) async {
    await start(tester, language: 'ar');
    expect(find.text('كم كيساً لديك؟'), findsOneWidget);
    expect(find.text('الخطوة 1 من 4'), findsOneWidget);

    await tap(tester, find.text('متابعة'));
    await tap(tester, find.text('من 4 إلى 6 مساءً'));
    expect(find.text('غداً قبل 7 مساءً'), findsOneWidget);
  });

  test('a saved window that has started is asked again, the rest stays', () {
    final slot = Slot.fromJson(window('s2', 16));
    final saved = BookingDraft.fresh()
        .choose(bags: 3, slot: slot)
        .at(BookingStep.review)
        .toJson();

    final before = BookingDraft.restore(saved, DateTime.utc(2026, 12, 31, 15));
    final after = BookingDraft.restore(saved, DateTime.utc(2026, 12, 31, 17));

    expect(before.step, BookingStep.review);
    expect(before.slot?.id, 's2');
    expect(after.step, BookingStep.slot);
    expect(after.slot, isNull);
    expect(after.bags, 3);
    expect(BookingDraft.restore('{"step":9}', DateTime(2026)).bags, 1);
  });
}

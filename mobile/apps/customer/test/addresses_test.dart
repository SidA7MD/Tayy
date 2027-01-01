import 'dart:convert';

import 'package:customer/features/addresses/location.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thiyabi_api/session/session.dart';
import 'package:thiyabi_api/thiyabi_api.dart';
import 'package:thiyabi_ui/thiyabi_ui.dart';

import 'fakes.dart';

/// Task 2.8: addresses with the phone's own position.
void main() {
  late FakeServer server;
  late List<Map<String, Object?>> saved;

  Map<String, Object?> address(
    String id,
    String label, {
    bool isDefault = false,
  }) => {
    'id': id,
    'kind': 'home',
    'label': label,
    'zone': {
      'id': 'z1',
      'code': 'teyarett',
      'name': {'ar': 'تيارت', 'fr': 'Teyarett'},
      'isOpen': true,
    },
    'line': 'Îlot B',
    'driverNote': null,
    'location': {'lat': 18.1265, 'lng': -15.9558},
    'isDefault': isDefault,
  };

  MemoryTokens signedIn() =>
      MemoryTokens()..tokens = const StoredTokens(access: 'a', refresh: 'r');

  Map<String, dynamic> lastBody(String method) => jsonDecode(
    server.seen.lastWhere((r) => r.method == method).data as String,
  ) as Map<String, dynamic>;

  setUp(() {
    saved = [address('a1', 'Chez moi', isDefault: true)];
    server = FakeServer()
      ..on('GET', '/public/config', (_) => (200, config()))
      ..on('GET', '/customer/home', (_) => (200, home()))
      ..on(
        'GET',
        '/customer/me',
        (_) => (
          200,
          {
            'id': 'c1',
            'fullName': 'Mariem Ahmed',
            'phone': '+22222000031',
            'locale': 'fr',
            'zone': address('a1', '')['zone'],
            'pushOrders': true,
            'pushOffers': false,
          },
        ),
      )
      ..on(
        'GET',
        '/public/zones',
        (_) => (
          200,
          [
            address('a1', '')['zone'],
            {
              'id': 'z2',
              'code': 'ksar',
              'name': {'ar': 'لكصر', 'fr': 'Ksar'},
              'isOpen': false,
            },
          ],
        ),
      )
      ..on('GET', '/customer/addresses', (_) => (200, saved))
      ..on('POST', '/customer/addresses', (_) {
        final added = address('a2', 'Bureau');
        saved = [...saved, added];
        return (201, added);
      });
  });

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.pumpAndSettle();
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  Future<void> openList(
    WidgetTester tester, {
    Future<Located> Function()? locate,
  }) async {
    await openApp(tester, server, tokens: signedIn(), locate: locate);
    await tap(tester, 'Compte');
    await tap(tester, 'Mes adresses');
  }

  Future<Located> atTheDoor() async =>
      Located(Point(lat: 18.13, lng: -15.95), meters: 8);

  testWidgets('a new address takes the position of the phone', (tester) async {
    await openList(tester, locate: atTheDoor);
    expect(find.text('Chez moi'), findsOneWidget);
    expect(find.text('Par défaut'), findsOneWidget);

    await tap(tester, 'Ajouter une adresse');
    await tap(tester, 'Bureau');
    await tap(tester, 'Enregistrer l’adresse');
    expect(find.text('Indiquez d’abord votre position'), findsOneWidget);
    expect(find.text('Décrivez où se trouve la maison'), findsOneWidget);

    await tap(tester, 'Utiliser ma position');
    expect(find.text('Position enregistrée'), findsOneWidget);
    expect(find.textContaining('À 8 m près'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('Rue et maison')),
      'Avenue principale',
    );
    await tap(tester, 'Enregistrer l’adresse');

    expect(find.text('Mes adresses'), findsOneWidget);
    expect(find.text('Bureau'), findsOneWidget);
    expect(lastBody('POST'), {
      'kind': 'work',
      'label': 'Bureau',
      'zoneId': 'z1', // the only open district
      'line': 'Avenue principale',
      'location': {'lat': 18.13, 'lng': -15.95},
      'isDefault': false,
    });
  });

  testWidgets('a refused position says what to do, and can be asked again', (
    tester,
  ) async {
    var trouble = true;
    await openList(
      tester,
      locate: () async => trouble
          ? throw const LocationException(LocationTrouble.blocked)
          : atTheDoor(),
    );
    await tap(tester, 'Ajouter une adresse');
    await tap(tester, 'Utiliser ma position');
    expect(find.textContaining('réglages du téléphone'), findsOneWidget);
    expect(find.text('Ouvrir les réglages'), findsOneWidget);

    trouble = false;
    await tap(tester, 'Utiliser ma position');
    expect(find.text('Position enregistrée'), findsOneWidget);
    expect(find.text('Ouvrir les réglages'), findsNothing);
  });

  testWidgets('a pin outside the district is explained, nothing is lost', (
    tester,
  ) async {
    server.on(
      'POST',
      '/customer/addresses',
      (_) => (422, problem('location_outside_zone')),
    );
    await openList(tester, locate: atTheDoor);
    await tap(tester, 'Ajouter une adresse');
    await tap(tester, 'Utiliser ma position');
    await tester.enterText(
      find.byKey(const ValueKey('Rue et maison')),
      'Avenue principale',
    );
    await tap(tester, 'Enregistrer l’adresse');

    expect(find.textContaining('en dehors du quartier'), findsOneWidget);
    expect(find.text('Avenue principale'), findsOneWidget);
  });

  testWidgets('a change keeps the pin, and an address in use stays', (
    tester,
  ) async {
    server
      ..on(
        'PATCH',
        '/customer/addresses/a1',
        (_) => (200, address('a1', 'Maison', isDefault: true)),
      )
      ..on(
        'DELETE',
        '/customer/addresses/a1',
        (_) => (409, problem('address_in_use')),
      );
    await openList(tester);
    await tap(tester, 'Chez moi');
    await tap(tester, 'Supprimer l’adresse');
    await tester.tap(find.text('Supprimer l’adresse').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('commande en cours'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('Rue et maison')),
      'Îlot C',
    );
    await tap(tester, 'Enregistrer l’adresse');
    expect(lastBody('PATCH')['line'], 'Îlot C');
    expect(lastBody('PATCH')['location'], {'lat': 18.1265, 'lng': -15.9558});
    expect(find.text('Mes adresses'), findsOneWidget);
  });
}

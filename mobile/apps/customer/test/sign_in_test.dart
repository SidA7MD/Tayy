import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thiyabi_api/session/session.dart';

import 'fakes.dart';

/// Task 1.11: welcome, sign-in, sign-up and sign-out, on the API's answers (docs/openapi.yaml).
void main() {
  late FakeServer server;

  const tokens = {
    'accessToken': 'access-1',
    'expiresInSeconds': 900,
    'refreshToken': 'refresh-1',
  };
  const me = {
    'id': '01970000-0000-7000-8000-000000000031',
    'fullName': 'Mariem Ahmed',
    'phone': '+22222000031',
    'zone': {
      'id': 'z1',
      'code': 'teyarett',
      'name': {'ar': 'تيارت', 'fr': 'Teyarett'},
      'isOpen': true,
    },
    'locale': 'fr',
    'pushOrders': true,
    'pushOffers': false,
  };
  Map<String, Object?> challenge({String channel = 'whatsapp'}) => {
    'challengeId': 'c1',
    'codeLength': 4,
    'channel': channel,
    'resendAfterSeconds': 30,
    'expiresInSeconds': 300,
  };
  Map<String, dynamic> body(dynamic data) => data is String
      ? jsonDecode(data) as Map<String, dynamic>
      : data as Map<String, dynamic>;

  setUp(() {
    server = FakeServer()
      ..on('GET', '/public/config', (_) => (200, config()))
      ..on(
        'GET',
        '/public/zones',
        (_) => (
          200,
          [
            {
              'id': 'z1',
              'code': 'teyarett',
              'name': {'ar': 'تيارت', 'fr': 'Teyarett'},
              'isOpen': true,
            },
            {
              'id': 'z2',
              'code': 'ksar',
              'name': {'ar': 'لكصر', 'fr': 'Ksar'},
              'isOpen': false,
            },
          ],
        ),
      )
      ..on('POST', '/auth/otp', (_) => (200, challenge()))
      ..on('GET', '/customer/me', (_) => (200, me))
      ..on('GET', '/customer/home', (_) => (200, home()))
      ..on('POST', '/auth/logout', (_) => (204, null));
  });

  Future<void> typePhoneAndContinue(WidgetTester tester, String digits) async {
    await tester.enterText(find.byType(EditableText).first, digits);
    await tester.tap(find.text('Recevoir le code'));
    await tester.pumpAndSettle();
  }

  Future<void> typeCode(WidgetTester tester, String code) async {
    await tester.enterText(find.byKey(const Key('code')), code);
    await tester.pumpAndSettle();
  }

  testWidgets(
    'a customer signs in with the WhatsApp code and lands on the home screen',
    (tester) async {
      server.on(
        'POST',
        '/auth/otp/verify',
        (_) => (
          200,
          {'outcome': 'signed_in', 'tokens': tokens, 'signupToken': null},
        ),
      );
      final store = MemoryTokens();

      await openApp(tester, server, tokens: store);
      await tester.tap(find.text('J’ai un compte'));
      await tester.pumpAndSettle();
      await typePhoneAndContinue(tester, '22000031');

      final asked = body(
        server.seen.lastWhere((r) => r.path.endsWith('/auth/otp')).data,
      );
      expect(asked['phone'], '+22222000031');
      expect(asked['purpose'], 'login');
      expect(find.textContaining('par WhatsApp'), findsOneWidget);

      await typeCode(tester, '0000');

      expect(find.textContaining(', Mariem'), findsOneWidget);
      expect(store.tokens?.access, 'access-1');
      final verified = body(
        server.seen.lastWhere((r) => r.path.endsWith('/auth/otp/verify')).data,
      );
      expect(verified['code'], '0000');
      expect((verified['device'] as Map)['platform'], 'android');
    },
  );

  testWidgets('a wrong number is refused before asking for a code', (
    tester,
  ) async {
    await openApp(tester, server);
    await tester.tap(find.text('J’ai un compte'));
    await tester.pumpAndSettle();

    await typePhoneAndContinue(tester, '12345');

    expect(find.textContaining('numéro mauritanien'), findsOneWidget);
    expect(server.seen.where((r) => r.path.endsWith('/auth/otp')), isEmpty);
  });

  testWidgets('a wrong code says so and empties the boxes', (tester) async {
    server.on('POST', '/auth/otp/verify', (_) => (422, problem('otp_invalid')));
    await openApp(tester, server);
    await tester.tap(find.text('J’ai un compte'));
    await tester.pumpAndSettle();
    await typePhoneAndContinue(tester, '22000031');

    await typeCode(tester, '9999');

    expect(find.text('Code incorrect'), findsOneWidget);
    expect(find.text('9'), findsNothing);
  });

  testWidgets(
    'a new phone that tried to sign in finishes by creating its account',
    (tester) async {
      server
        ..on(
          'POST',
          '/auth/otp/verify',
          (_) => (
            200,
            {
              'outcome': 'signup_required',
              'tokens': null,
              'signupToken': 'proof-1',
            },
          ),
        )
        ..on('POST', '/auth/signup', (_) => (201, tokens));
      await openApp(tester, server);
      await tester.tap(find.text('J’ai un compte'));
      await tester.pumpAndSettle();
      await typePhoneAndContinue(tester, '44000099');
      await typeCode(tester, '0000');

      expect(find.textContaining('pas encore de compte'), findsOneWidget);
      await tester.enterText(
        find.byType(EditableText).first,
        'Khadijetou Mint Ali',
      );
      await tester.tap(find.text('Choisir un quartier'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Teyarett'));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('J’accepte'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Créer mon compte'));
      await tester.pumpAndSettle();

      final signup = body(
        server.seen.lastWhere((r) => r.path.endsWith('/auth/signup')).data,
      );
      expect(signup['signupToken'], 'proof-1');
      expect(signup['fullName'], 'Khadijetou Mint Ali');
      expect(signup['zoneId'], 'z1');
      expect(signup['acceptedTermsVersion'], '2026-12');
      expect(signup['locale'], 'fr');
      expect(
        server.seen.where((r) => r.path.endsWith('/auth/otp')),
        hasLength(1),
      ); // no second code
      expect(find.textContaining(', Mariem'), findsOneWidget);
    },
  );

  testWidgets(
    'signing up needs the terms ticked, then one code creates the account',
    (tester) async {
      server
        ..on(
          'POST',
          '/auth/otp/verify',
          (_) => (
            200,
            {
              'outcome': 'signup_required',
              'tokens': null,
              'signupToken': 'proof-2',
            },
          ),
        )
        ..on('POST', '/auth/signup', (_) => (201, tokens));
      await openApp(tester, server);
      await tester.tap(find.text('Commencer'));
      await tester.pumpAndSettle();

      final fields = find.byType(EditableText);
      await tester.enterText(fields.at(0), 'Khadijetou Mint Ali');
      await tester.enterText(fields.at(1), '44000098');
      await tester.tap(find.text('Choisir un quartier'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ksar'));
      await tester.pumpAndSettle();
      expect(find.text('Bientôt'), findsOneWidget);
      await tester.tap(find.text('Créer mon compte'));
      await tester.pumpAndSettle();
      expect(find.text('Vous devez accepter les conditions'), findsOneWidget);
      expect(server.seen.where((r) => r.path.endsWith('/auth/otp')), isEmpty);

      await tester.tap(find.textContaining('J’accepte'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Créer mon compte'));
      await tester.pumpAndSettle();
      expect(
        body(
          server.seen.lastWhere((r) => r.path.endsWith('/auth/otp')).data,
        )['purpose'],
        'signup',
      );
      await typeCode(tester, '0000');

      expect(
        body(
          server.seen.lastWhere((r) => r.path.endsWith('/auth/signup')).data,
        )['zoneId'],
        'z2',
      );
      expect(find.textContaining(', Mariem'), findsOneWidget);
    },
  );

  testWidgets(
    'signing out returns to the welcome screen and forgets the tokens',
    (tester) async {
      final store = MemoryTokens()
        ..tokens = const StoredTokens(access: 'a', refresh: 'r');
      await openApp(tester, server, tokens: store);
      await tester.tap(find.text('Compte'));
      await tester.pumpAndSettle();
      expect(find.text('Mariem Ahmed'), findsOneWidget);

      await tester.tap(find.text('Se déconnecter'));
      await tester.pumpAndSettle();

      expect(find.text('Commencer'), findsOneWidget);
      expect(store.tokens, isNull);
      expect(
        server.seen.where((r) => r.path.endsWith('/auth/logout')),
        hasLength(1),
      );
    },
  );

  testWidgets(
    'in Arabic the screens mirror, and the code waits before a new one',
    (tester) async {
      await openApp(tester, server, language: 'ar');
      expect(
        Directionality.of(tester.element(find.text('لدي حساب'))),
        TextDirection.rtl,
      );

      await tester.tap(find.text('لدي حساب'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText).first, '22000031');
      await tester.tap(find.text('أرسل لي الرمز'));
      await tester.pumpAndSettle();

      expect(find.textContaining('واتساب'), findsOneWidget);
      expect(find.text('إعادة الإرسال بعد 30 ث'), findsOneWidget);
      await tester.pump(const Duration(seconds: 31));
      expect(find.text('إعادة إرسال الرمز'), findsOneWidget);
    },
  );
}

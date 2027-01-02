import 'dart:convert';
import 'dart:typed_data';

import 'package:customer/app.dart';
import 'package:customer/features/addresses/location.dart';
import 'package:customer/features/sign_in/sign_in_controller.dart';
import 'package:customer/providers.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:thiyabi_api/session/session.dart';
import 'package:thiyabi_core/thiyabi_core.dart';
import 'package:thiyabi_ui/thiyabi_ui.dart';

/// The answers of the API, path by path, as the contract writes them.
class FakeServer implements HttpClientAdapter {
  final answers = <String, (int, Object?) Function(RequestOptions request)>{};
  final seen = <RequestOptions>[];
  bool offline = false;

  void on(
    String method,
    String path,
    (int, Object?) Function(RequestOptions request) answer,
  ) => answers['$method $path'] = answer;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    seen.add(options);
    if (offline) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'offline',
      );
    }
    final key = answers.keys.firstWhere(
      (k) =>
          k ==
          '${options.method} ${Uri.parse(options.path).path.replaceFirst('/v1', '')}',
      orElse: () =>
          throw StateError('no answer for ${options.method} ${options.path}'),
    );
    final (status, body) = answers[key]!(options);
    return ResponseBody.fromString(
      body == null ? '' : jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class MemoryTokens implements TokenStore {
  StoredTokens? tokens;

  @override
  Future<void> clear() async => tokens = null;

  @override
  Future<StoredTokens?> read() async => tokens;

  @override
  Future<void> write(StoredTokens t) async => tokens = t;
}

class MemoryPreferences extends Preferences {
  String? saved;

  @override
  Future<String?> language() async => saved;

  @override
  Future<void> setLanguage(String code) async => saved = code;

  String? draft;

  @override
  Future<String?> bookingDraft() async => draft;

  @override
  Future<void> setBookingDraft(String? json) async => draft = json;
}

Map<String, Object?> config({
  bool maintenance = false,
  Map<String, Object?>? message,
  Map<String, Object?> minVersion = const {},
}) => {
  'maintenance': maintenance,
  'maintenanceMessage': message,
  'minVersion': minVersion,
  'supportWhatsApp': '+22245000000',
  'supportHours': '08:00-22:00',
  'termsVersion': '2026-12',
  'termsUrl': 'https://thiyabi.mr/terms',
  'privacyUrl': 'https://thiyabi.mr/privacy',
  'bankilyEnabled': false,
  'bookingDays': 4,
};

Map<String, Object?> problem(String code, {String? traceId}) => {
  'type': 'https://api.thiyabi.mr/errors/$code',
  'title': code,
  'status': 400,
  'code': code,
  'traceId': ?traceId,
};

/// An empty home: signed in, nothing ordered yet.
Map<String, Object?> home({
  Map<String, Object?>? nextSlot,
  List<Map<String, Object?>> activeOrders = const [],
  Map<String, Object?>? defaultAddress,
  Map<String, Object?>? booking,
}) => {
  'firstName': 'Mariem',
  'defaultAddress': defaultAddress,
  'nextSlot': nextSlot,
  'categories': [
    {
      'id': 'boubou',
      'code': 'boubou',
      'name': {'ar': 'دراعة', 'fr': 'Boubou'},
      'icon': 'boubou',
      'price': 52,
    },
  ],
  'activeOrders': activeOrders,
  'unreadNotifications': 0,
  'booking':
      booking ??
      {
        'state': nextSlot == null ? 'closed' : 'open',
        'closesAt': nextSlot?['from'],
        'opensAt': null,
      },
};

/// The whole app, on the fake server, in the given language.
Future<void> openApp(
  WidgetTester tester,
  FakeServer server, {
  String language = 'fr',
  MemoryTokens? tokens,
  DateTime? now,
  MemoryPreferences? preferences,
  Future<Located> Function()? locate,
}) async {
  await initializeDateFormatting();
  tester.view.physicalSize = const Size(390, 800) * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sessionProvider.overrideWithValue(
          ThiyabiSession(
            baseUrl: 'https://api.test/v1',
            store: tokens ?? MemoryTokens(),
            adapter: server,
          ),
        ),
        preferencesProvider.overrideWithValue(
          preferences ?? MemoryPreferences(),
        ),
        if (locate != null) locateProvider.overrideWithValue(locate),
        initialSignedInProvider.overrideWithValue(tokens?.tokens != null),
        initialLocaleProvider.overrideWithValue(Locale(language)),
        clockProvider.overrideWithValue(
          () => now ?? DateTime.utc(2026, 12, 31, 10),
        ),
      ],
      child: const CustomerApp(),
    ),
  );
  await tester.pumpAndSettle();
}

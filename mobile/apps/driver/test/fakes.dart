import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:driver/app.dart';
import 'package:driver/calls.dart';
import 'package:driver/features/day/day_repository.dart';
import 'package:driver/features/sign_in/sign_in_controller.dart';
import 'package:driver/providers.dart';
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

  /// The writes, in the order they came.
  List<String> get writes => [
    for (final r in seen)
      if (r.method == 'POST') _path(r),
  ];

  static String _path(RequestOptions r) =>
      Uri.parse(r.path).path.replaceFirst('/v1', '');

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (offline) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'offline',
      );
    }
    seen.add(options);
    final answer = answers['${options.method} ${_path(options)}'];
    if (answer == null) {
      throw StateError('no answer for ${options.method} ${options.path}');
    }
    final (status, body) = answer(options);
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
  MemoryTokens([this.tokens]);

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
  String? day;
  String? queue;
  String? phone;

  @override
  Future<String?> language() async => saved;

  @override
  Future<void> setLanguage(String code) async => saved = code;

  @override
  Future<String?> driverDay() async => day;

  @override
  Future<void> setDriverDay(String? json) async => day = json;

  @override
  Future<String?> driverQueue() async => queue;

  @override
  Future<void> setDriverQueue(String? json) async => queue = json;

  @override
  Future<String?> driverPhone() async => phone;

  @override
  Future<void> setDriverPhone(String? value) async => phone = value;
}

const config = {
  'maintenance': false,
  'maintenanceMessage': null,
  'minVersion': <String, Object?>{},
  'supportWhatsApp': '+22245000000',
  'supportHours': '08:00-22:00',
  'termsVersion': '2026-12',
  'termsUrl': 'https://thiyabi.mr/terms',
  'privacyUrl': 'https://thiyabi.mr/privacy',
  'bankilyEnabled': false,
  'bookingDays': 4,
};

Map<String, Object?> problem(String code, int status) => {
  'type': 'https://api.thiyabi.mr/errors/$code',
  'title': code,
  'status': status,
  'code': code,
};

/// A server that keeps the round of docs/02-product.md, TY-2481 and TY-2468, and moves it as the API does.
class RoundServer extends FakeServer {
  RoundServer() {
    on('GET', '/public/config', (_) => (200, config));
    on(
      'GET',
      '/driver/me',
      (_) => (
        200,
        {
          'id': 'd1',
          'fullName': 'Sidi Brahim',
          'phone': '+22236000011',
          'vehicle': 'Moto',
          'onDuty': onDuty,
          'cashLimit': 10000,
        },
      ),
    );
    on('PUT', '/driver/duty', (r) {
      onDuty = body(r)['onDuty'] as bool;
      return answers['GET /driver/me']!(r);
    });
    on('GET', '/driver/round', (_) => (200, round()));
    on('GET', '/driver/rounds', (_) => (200, coming));
    on('GET', '/driver/cash', (_) => (200, statement()));
    on('GET', '/driver/cash/handovers', (_) => (200, handovers));
    on('POST', '/driver/cash/handovers', (r) {
      handovers.insert(0, handover('h1', body(r)['declared'] as int));
      cash = 0;
      return (201, handovers.first);
    });
    on(
      'GET',
      '/driver/history',
      (r) => (
        200,
        r.uri.queryParameters['month'] == '2027-01'
            ? {
                'month': '2027-01',
                'missions': 2,
                'cash': 638,
                'days': [
                  {
                    'day': '2027-01-04',
                    'cash': 638,
                    'missions': [
                      {
                        'orderCode': 'TY-2466',
                        'type': 'delivery',
                        'at': '2027-01-04T15:05:00Z',
                        'cash': 638,
                      },
                      {
                        'orderCode': 'TY-2470',
                        'type': 'pickup',
                        'at': '2027-01-04T12:45:00Z',
                        'cash': 0,
                      },
                    ],
                  },
                ],
              }
            : {
                'month': r.uri.queryParameters['month'],
                'missions': 0,
                'cash': 0,
                'days': <Object?>[],
              },
      ),
    );
    for (final id in statuses.keys) {
      on('GET', '/driver/stops/$id', (_) => (200, stop(id)));
      for (final (action, status) in const [
        ('start', 'en_route'),
        ('arrive', 'arrived'),
        ('pickup', 'done'),
        ('dropoff', 'handed_over'),
        ('collect', 'done'),
        ('deliver', 'done'),
        ('fail', 'failed'),
      ]) {
        on('POST', '/driver/stops/$id/$action', (r) {
          statuses[id] = status;
          // One visit: the other bags at this laundry set off and arrive too.
          if (_laundry(id) && (action == 'start' || action == 'arrive')) {
            for (final other in const ['s2', 's3']) {
              final waits = const {
                'pending',
                'en_route',
              }.contains(statuses[other]);
              if (waits && (other == 's3' || statuses['s1'] == 'done')) {
                statuses[other] = status;
              }
            }
          }
          if (action == 'pickup') {
            letters = (body(r)['bagLetters'] as List).cast<String>();
          }
          return (
            200,
            {
              'stop': stop(id),
              'cashOnHand': cash,
              'remaining': 0,
              'nextStopId': null,
            },
          );
        });
      }
    }
  }

  /// The days after today.
  var coming = <Map<String, Object?>>[];

  /// The stops of the first coming day also open. Once started they belong to today, as the API does.
  void comingDetails() {
    final stops = coming.first['stops']! as List<Map<String, Object?>>;
    for (final (i, summary) in stops.indexed) {
      final laundry = (summary['type']! as String).startsWith('laundry');
      Map<String, Object?> details() => {
        ...stop(laundry ? 's2' : 's1'),
        'id': summary['id'],
        'type': summary['type'],
        'status': summary['status'],
        'orderId': 'c',
        'orderCode': summary['orderCode'],
        'bagLetters': <String>[],
      };
      on('GET', '/driver/stops/${summary['id']}', (_) => (200, details()));
      if (i > 0) continue;
      on('POST', '/driver/stops/${summary['id']}/start', (_) {
        summary['status'] = 'en_route';
        coming = [];
        on('GET', '/driver/round', (_) {
          final today = round();
          return (
            200,
            {
              ...today,
              'stops': [...today['stops']! as List, ...stops],
            },
          );
        });
        return (
          200,
          {
            'stop': details(),
            'cashOnHand': 0,
            'remaining': 1,
            'nextStopId': null,
          },
        );
      });
    }
  }

  static Map<String, Object?> comingDay(
    String day, {
    List<String> types = const ['pickup', 'laundry_dropoff'],
    String code = 'TY-2484',
  }) => {
    'day': day,
    'remaining': 2,
    'done': 0,
    'cashOnHand': 0,
    'version': 1,
    'notReady': <Object>[],
    'waitingOrders': 0,
    'sentAt': null,
    'stops': [
      for (final (i, type) in types.indexed)
        {
          'id': 'c$i',
          'type': type,
          'status': 'pending',
          'position': i + 1,
          'title': i == 0 ? 'Fatimetou Mint Sidi' : 'Al-Baraka',
          'zone': i == 0 ? {'ar': 'تيارت', 'fr': 'Teyarett'} : null,
          'from': i == 0 ? '${day}T16:00:00Z' : null,
          'to': i == 0 ? '${day}T18:00:00Z' : null,
          'orderCode': code,
          'bags': 2,
          'expectedAt': null,
        },
    ],
  };

  final handovers = <Map<String, Object?>>[
    handover('h0', 1200, counted: 1190, expected: 1200),
  ];

  static Map<String, Object?> handover(
    String id,
    int declared, {
    int? counted,
    int expected = 2340,
  }) => {
    'id': id,
    'driverName': 'Sidi Brahim',
    'expected': expected,
    'declared': declared,
    'counted': counted,
    'difference': counted == null ? null : counted - expected,
    'status': counted == null ? 'declared' : 'confirmed',
    'declaredAt': '2027-01-04T20:30:00Z',
  };

  Map<String, Object?> statement() => {
    'balance': cash,
    'lines': [
      if (cash > 0)
        {
          'orderCode': 'TY-2466',
          'customer': 'Mariem Ahmed',
          'amount': cash,
          'at': '2027-01-04T15:05:00Z',
        },
    ],
    'tasksDone': 9,
    'openHandover': handovers
        .where((h) => h['status'] == 'declared')
        .firstOrNull,
  };

  bool onDuty = true;
  int cash = 2340;
  List<String> letters = [];

  /// The hours of the evening, by stop, and what the laundry has not finished.
  final expected = <String, String>{};
  var notReady = <Map<String, Object?>>[];
  int waiting = 0;
  String? sentAt;
  final statuses = {
    's1': 'pending',
    's2': 'pending',
    's3': 'pending',
    's4': 'pending',
  };
  static const _types = {
    's1': 'pickup',
    's2': 'laundry_dropoff',
    's3': 'laundry_collect',
    's4': 'delivery',
  };

  static Map<String, dynamic> body(RequestOptions r) => r.data is String
      ? jsonDecode(r.data as String) as Map<String, dynamic>
      : (jsonDecode(jsonEncode(r.data)) as Map<String, dynamic>);

  bool _first(String id) => id == 's1' || id == 's2';
  bool _laundry(String id) => id == 's2' || id == 's3';
  String _code(String id) => _first(id) ? 'TY-2481' : 'TY-2468';

  Map<String, Object?> round() => {
    'day': '2027-01-04',
    'remaining': 4,
    'done': 0,
    'cashOnHand': cash,
    'version': 1,
    'notReady': notReady,
    'waitingOrders': waiting,
    'sentAt': sentAt,
    'stops': [
      for (final (i, id) in statuses.keys.indexed)
        {
          'id': id,
          'type': _types[id],
          'status': statuses[id],
          'position': i + 1,
          'title': _laundry(id) ? 'En-Nour' : _name(id),
          'zone': _laundry(id) ? null : {'ar': 'تيارت', 'fr': 'Teyarett'},
          'from': id == 's1' ? '2027-01-04T16:00:00Z' : null,
          'to': switch (id) {
            's1' => '2027-01-04T18:00:00Z',
            's4' => '2027-01-04T19:00:00Z',
            _ => null,
          },
          'orderCode': _code(id),
          'bags': _first(id) ? 2 : 1,
          'expectedAt': expected[id],
        },
    ],
  };

  String _name(String id) => id == 's1' ? 'Mariem Ahmed' : 'Aïcha Mohamed';

  Map<String, Object?> stop(String id) => {
    'id': id,
    'type': _types[id],
    'status': statuses[id],
    'orderId': _first(id) ? 'o1' : 'o2',
    'orderCode': _code(id),
    'contact': {
      'name': _laundry(id) ? 'En-Nour' : _name(id),
      'phone': '+22245000000',
    },
    'line': _laundry(id) ? 'Avenue principale' : 'Îlot K, villa 214',
    'note': id == 's1' ? 'Porte bleue, sonnez deux fois' : null,
    'location': {'lat': 18.1265, 'lng': -15.9558},
    'from': null,
    'to': null,
    'bagLetters': _first(id) ? letters : ['A'],
    'expectedBags': _first(id) ? 2 : 1,
    'pieces': _first(id) ? null : 11,
    'codeRequired': id == 's1' || id == 's3',
    'laundryDueAt': id == 's2' ? '2027-01-05T14:00:00Z' : null,
    'amountDue': id == 's4' ? 362 : null,
    'paymentMethod': id == 's4' ? 'cash' : null,
  };
}

/// What the app asked the phone to do.
class Phone {
  final calls = <String>[];
  final directions = <String>[];
  String? photo;
}

/// The whole app, on the fake server, in the given language.
Future<void> openApp(
  WidgetTester tester,
  FakeServer server, {
  String language = 'fr',
  MemoryTokens? tokens,
  MemoryPreferences? preferences,
  Phone? phone,
  DateTime Function()? clock,
}) async {
  await initializeDateFormatting();
  tester.view.physicalSize = const Size(390, 1400) * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final store = tokens ?? MemoryTokens();
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      overrides: [
        sessionProvider.overrideWithValue(
          ThiyabiSession(
            baseUrl: 'https://api.test/v1',
            store: store,
            adapter: server,
          ),
        ),
        uploadProvider.overrideWithValue(Dio()..httpClientAdapter = server),
        preferencesProvider.overrideWithValue(
          preferences ?? MemoryPreferences(),
        ),
        initialSignedInProvider.overrideWithValue(store.tokens != null),
        initialLocaleProvider.overrideWithValue(Locale(language)),
        clockProvider.overrideWithValue(
          clock ?? () => DateTime.utc(2027, 1, 4, 16),
        ),
        callProvider.overrideWithValue((n) async => phone?.calls.add(n)),
        directionsProvider.overrideWithValue(
          (lat, lng) async => phone?.directions.add('$lat,$lng'),
        ),
        cameraProvider.overrideWithValue(() async => phone?.photo),
      ],
      child: const DriverApp(),
    ),
  );
  await tester.pumpAndSettle();
}

MemoryTokens signedIn() =>
    MemoryTokens(const StoredTokens(access: 'a', refresh: 'r'));

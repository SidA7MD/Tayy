import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:laundry/app.dart';
import 'package:laundry/calls.dart';
import 'package:laundry/features/jobs/jobs_repository.dart';
import 'package:laundry/features/sign_in/sign_in_controller.dart';
import 'package:laundry/providers.dart';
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
  String? jobs;
  String? counts;

  @override
  Future<String?> language() async => saved;

  @override
  Future<void> setLanguage(String code) async => saved = code;

  @override
  Future<String?> laundryJobs() async => jobs;

  @override
  Future<void> setLaundryJobs(String? json) async => jobs = json;

  @override
  Future<String?> laundryCounts() async => counts;

  @override
  Future<void> setLaundryCounts(String? json) async => counts = json;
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

/// En-Nour and its jobs, moving as the API moves them. Two bags of TY-2481, 19 pieces, 600 MRU.
class LaundryServer extends FakeServer {
  LaundryServer() {
    on('GET', '/public/config', (_) => (200, config));
    on('GET', '/laundry/me', (_) => (200, me));
    on('GET', '/laundry/jobs', (_) => (200, [...jobs.values]));
    on('PUT', '/laundry/availability', (r) {
      accepting = body(r)['acceptingJobs'] as bool;
      return (200, me);
    });
    on(
      'GET',
      '/laundry/earnings',
      (_) => (
        200,
        {
          'total': 22560,
          'nextPayoutOn': '2027-01-07',
          'days': [
            {'day': '2027-01-04', 'orders': 11, 'pieces': 201, 'amount': 6030},
            {'day': '2027-01-03', 'orders': 1, 'pieces': 551, 'amount': 16530},
          ],
          'lastPayout': payout,
        },
      ),
    );
    on(
      'GET',
      '/laundry/payouts',
      (_) => (
        200,
        {
          'items': [payout],
          'nextCursor': null,
        },
      ),
    );
    on(
      'GET',
      '/laundry/payouts/p1/orders',
      (_) => (
        200,
        [
          past('o7', 'TY-2466', amount: 310, payment: 'paid'),
          past('o8', 'TY-2463', amount: 250, payment: 'paid'),
        ],
      ),
    );
    on('GET', '/laundry/history', (r) {
      final q = r.uri.queryParameters;
      final search = q['q'];
      final items = search == null
          ? q['month'] == '2027-01'
                ? [past('o9', 'TY-2490')]
                : <Map<String, Object?>>[]
          : [
              if ('2466'.contains(search))
                past('o7', 'TY-2466', amount: 310, payment: 'paid'),
            ];
      return (
        200,
        {
          'month': search == null ? q['month'] : null,
          'orders': items.length,
          'pieces': items.length * 19,
          'amount': items.fold<int>(0, (sum, i) => sum + (i['amount']! as int)),
          'items': items,
          'nextCursor': null,
        },
      );
    });
    on('GET', '/laundry/jobs/o9', (_) {
      return (
        200,
        {
          ...job('o9', 'TY-2490', state: 'collected'),
          'pieces': 19,
          'amount': 600,
          'categories': _categories({'boubou': 4, 'melhfa': 5, 'other': 10}),
        },
      );
    });
    on('POST', '/auth/logout', (_) => (204, null));
    on('POST', '/laundry/jobs/o1/receive', (_) => _move({'state': 'to_count'}));
    on('POST', '/laundry/jobs/o1/count', (r) {
      final pieces = {
        for (final item in body(r)['items'] as List)
          (item as Map)['categoryId'] as String: item['quantity'] as int,
      };
      return _move({
        'state': 'washing',
        'pieces': pieces.values.fold<int>(0, (a, b) => a + b),
        'amount': [for (final c in prices.keys) prices[c]! * (pieces[c] ?? 0)]
            .fold<int>(0, (a, b) => a + b),
        'countEditableUntil': '2027-01-04T16:15:00Z',
        'categories': _categories(pieces),
      });
    });
    on(
      'POST',
      '/laundry/jobs/o1/ready',
      (_) => _move({
        'state': 'ready',
        'collectionCode': '7302',
        'countEditableUntil': null,
      }),
    );
  }

  static const prices = {'boubou': 50, 'melhfa': 20, 'other': 30};
  static const _names = {
    'boubou': {'ar': 'دراعة', 'fr': 'Boubou'},
    'melhfa': {'ar': 'ملحفة', 'fr': 'Melhfa'},
    'other': {'ar': 'ملابس أخرى', 'fr': 'Autres vêtements'},
  };

  bool accepting = true;

  /// The hours of the evening, when the team has chosen them.
  String? warnAt;
  String? visitAt;

  static const payout = {
    'id': 'p1',
    'laundryName': 'En-Nour',
    'cutoffAt': '2026-12-31T00:00:00Z',
    'orders': 41,
    'amount': 31200,
    'status': 'paid',
    'reference': 'BK-88120',
    'paidAt': '2026-12-31T10:00:00Z',
    'payoutPhone': '+22245000401',
  };

  static Map<String, Object?> past(
    String id,
    String code, {
    int amount = 600,
    String payment = 'waiting',
  }) => {
    'orderId': id,
    'code': code,
    'readyAt': '2027-01-04T12:40:00Z',
    'pieces': 19,
    'amount': amount,
    'payment': payment,
  };

  Map<String, Object?> get me => {
    'id': 'l1',
    'name': {'ar': 'النور', 'fr': 'En-Nour'},
    'acceptingJobs': accepting,
    'dailyCapacity': 150,
    'loadToday': 86,
    'warnAt': warnAt,
    'visitAt': visitAt,
  };

  late final jobs = <String, Map<String, Object?>>{'o1': job('o1', 'TY-2481')};

  static List<Map<String, Object?>> _categories(Map<String, int>? pieces) => [
    for (final MapEntry(:key, :value) in prices.entries)
      {
        'id': key,
        'name': _names[key],
        'price': value,
        'quantity': pieces == null ? null : pieces[key] ?? 0,
      },
  ];

  static Map<String, Object?> job(
    String id,
    String code, {
    String state = 'incoming',
    List<String> letters = const ['A', 'B'],
    String dueAt = '2027-01-05T14:00:00Z',
    bool onHold = false,
  }) => {
    'orderId': id,
    'code': code,
    'state': state,
    'onHold': onHold,
    'bagLetters': letters,
    'separateWhites': true,
    'lightStarch': false,
    'dueAt': dueAt,
    'pieces': null,
    'amount': null,
    'collectionCode': null,
    'countEditableUntil': null,
    'categories': _categories(null),
  };

  (int, Object?) _move(Map<String, Object?> change) =>
      (200, jobs['o1'] = {...jobs['o1']!, ...change});

  static Map<String, dynamic> body(RequestOptions r) => r.data is String
      ? jsonDecode(r.data as String) as Map<String, dynamic>
      : (r.data as Map).cast<String, dynamic>();

  Map<String, dynamic> last(String action) =>
      body(seen.lastWhere((r) => r.path.endsWith('/$action')));
}

Future<void> openApp(
  WidgetTester tester,
  FakeServer server, {
  String language = 'fr',
  MemoryTokens? tokens,
  MemoryPreferences? preferences,
  List<String>? calls,
  String? photo,
  DateTime Function()? clock,
}) async {
  await initializeDateFormatting();
  tester.view.physicalSize = const Size(390, 1200) * 3;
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
        callProvider.overrideWithValue((n) async => calls?.add(n)),
        cameraProvider.overrideWithValue(() async => photo),
      ],
      child: const LaundryApp(),
    ),
  );
  await tester.pumpAndSettle();
}

MemoryTokens signedIn() =>
    MemoryTokens(const StoredTokens(access: 'a', refresh: 'r'));

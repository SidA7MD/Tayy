import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thiyabi_api/session/session.dart';
import 'package:thiyabi_api/thiyabi_api.dart';

void main() {
  late _Memory store;
  late _Server server;
  late ThiyabiSession session;

  setUp(() {
    store = _Memory();
    server = _Server();
    session = ThiyabiSession(
      baseUrl: 'https://api.test/v1',
      store: store,
      adapter: server,
    );
  });

  test('a signed-in call carries the access token', () async {
    await store.write(const StoredTokens(access: 'a1', refresh: 'r1'));
    server.on('/customer/me', (r) => (200, _me));

    await session.api.getCustomerAccountApi().getCustomer();

    expect(server.seen.single.headers['Authorization'], 'Bearer a1');
  });

  test('a 401 renews the tokens once and repeats the call', () async {
    await store.write(const StoredTokens(access: 'old', refresh: 'r1'));
    server.on(
      '/customer/me',
      (r) => r.headers['Authorization'] == 'Bearer new'
          ? (200, _me)
          : (401, _problem('unauthenticated')),
    );
    server.on(
      '/auth/refresh',
      (r) => (
        200,
        {'accessToken': 'new', 'expiresInSeconds': 900, 'refreshToken': 'r2'},
      ),
    );

    final me = await session.api.getCustomerAccountApi().getCustomer();

    expect(me.data!.fullName, 'Mariem Ahmed');
    expect((await store.read())!.refresh, 'r2');
    expect(
      server.seen.where((r) => r.path.endsWith('/auth/refresh')),
      hasLength(1),
    );
  });

  test('calls that fail together share one renewal', () async {
    await store.write(const StoredTokens(access: 'old', refresh: 'r1'));
    server.on(
      '/customer/me',
      (r) => r.headers['Authorization'] == 'Bearer new'
          ? (200, _me)
          : (401, _problem('unauthenticated')),
    );
    server.on(
      '/auth/refresh',
      (r) => (
        200,
        {'accessToken': 'new', 'expiresInSeconds': 900, 'refreshToken': 'r2'},
      ),
    );

    await Future.wait([
      for (var i = 0; i < 3; i++)
        session.api.getCustomerAccountApi().getCustomer(),
    ]);

    expect(
      server.seen.where((r) => r.path.endsWith('/auth/refresh')),
      hasLength(1),
    );
  });

  test('a refused renewal signs the phone out', () async {
    await store.write(const StoredTokens(access: 'old', refresh: 'stolen'));
    server.on('/customer/me', (r) => (401, _problem('unauthenticated')));
    server.on('/auth/refresh', (r) => (401, _problem('refresh_reused')));
    var signedOut = false;
    session.signedOut.listen((_) => signedOut = true);

    final problem = await session.api
        .getCustomerAccountApi()
        .getCustomer()
        .then<ApiProblem?>((_) => null, onError: ApiProblem.from);

    expect(problem!.code, 'unauthenticated');
    expect(await store.read(), isNull);
    await Future<void>.delayed(Duration.zero);
    expect(signedOut, isTrue);
  });

  test(
    'without network the tokens stay, and the problem says offline',
    () async {
      await store.write(const StoredTokens(access: 'old', refresh: 'r1'));
      server.offline = true;

      final problem = await session.api
          .getCustomerAccountApi()
          .getCustomer()
          .then<ApiProblem?>((_) => null, onError: ApiProblem.from);

      expect(problem!.offline, isTrue);
      expect(await store.read(), isNotNull);
    },
  );

  test('a refusal keeps its code, trace id and fields', () async {
    server.on(
      '/auth/otp',
      (r) => (
        400,
        {
          ..._problem('validation_failed'),
          'errors': {
            'phone': ['mauritanian_phone'],
          },
        },
      ),
    );

    final problem = await session.api
        .getSignInApi()
        .requestOtp(
          otpRequest: OtpRequest(
            phone: '+33600000000',
            purpose: OtpRequestPurposeEnum.login,
          ),
        )
        .then<ApiProblem?>((_) => null, onError: ApiProblem.from);

    expect(problem!.code, 'validation_failed');
    expect(problem.traceId, 't1');
    expect(problem.fields['phone'], ['mauritanian_phone']);
  });

  test(
    'signing out forgets the tokens even when the server cannot be reached',
    () async {
      await store.write(const StoredTokens(access: 'a1', refresh: 'r1'));
      server.offline = true;

      await session.end();

      expect(await store.read(), isNull);
    },
  );
}

const _me = {
  'id': '01970000-0000-7000-8000-000000000031',
  'fullName': 'Mariem Ahmed',
  'phone': '+22222000031',
  'zone': {
    'id': '01970000-0000-7000-8000-000000000101',
    'code': 'teyarett',
    'name': {'ar': 'تيارت', 'fr': 'Teyarett'},
    'isOpen': true,
  },
  'locale': 'ar',
  'pushOrders': true,
  'pushOffers': false,
};

Map<String, Object> _problem(String code) => {
  'type': 'x',
  'title': 'x',
  'status': 400,
  'code': code,
  'traceId': 't1',
};

class _Memory implements TokenStore {
  StoredTokens? tokens;

  @override
  Future<void> clear() async => tokens = null;

  @override
  Future<StoredTokens?> read() async => tokens;

  @override
  Future<void> write(StoredTokens t) async => tokens = t;
}

typedef _Answer = (int, Object) Function(RequestOptions request);

class _Server implements HttpClientAdapter {
  final _answers = <String, _Answer>{};
  final seen = <RequestOptions>[];
  bool offline = false;

  void on(String path, _Answer answer) => _answers[path] = answer;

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
    final answer = _answers.entries
        .firstWhere((e) => options.path.endsWith(e.key))
        .value;
    final (status, body) = answer(options);
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

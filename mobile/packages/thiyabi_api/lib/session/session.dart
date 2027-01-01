/// Written by hand, beside the generated client: the session, token renewal and errors.
library;

import 'dart:async';

import 'package:dio/dio.dart';
import 'package:thiyabi_api/thiyabi_api.dart';

/// The two tokens of a signed-in phone. Kept in secure storage, never printed.
class StoredTokens {
  const StoredTokens({required this.access, required this.refresh});

  final String access;
  final String refresh;
}

/// Where the tokens live: secure storage on a phone, memory in tests.
abstract interface class TokenStore {
  Future<StoredTokens?> read();
  Future<void> write(StoredTokens tokens);
  Future<void> clear();
}

/// An answer the app can act on: the API's `code`, or `offline` when the network did not answer.
class ApiProblem implements Exception {
  const ApiProblem(
    this.code, {
    this.status,
    this.traceId,
    this.fields = const {},
  });

  final String code;
  final int? status;
  final String? traceId;
  final Map<String, List<String>> fields;

  bool get offline => code == 'offline';

  /// Turns whatever a call threw into a problem. Anything unknown is `unknown`, with its trace id when there is one.
  static ApiProblem from(Object error) {
    if (error is ApiProblem) return error;
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map && data['code'] is String) {
        final fields = <String, List<String>>{
          if (data['errors'] case final Map errors)
            for (final MapEntry(:key, :value) in errors.entries)
              '$key': [for (final v in value as List) '$v'],
        };
        return ApiProblem(
          data['code'] as String,
          status: error.response?.statusCode,
          traceId: data['traceId'] as String?,
          fields: fields,
        );
      }
      if (error.response == null) return const ApiProblem('offline');
      return ApiProblem('unknown', status: error.response?.statusCode);
    }
    return const ApiProblem('unknown');
  }

  @override
  String toString() => 'ApiProblem($code, $status)';
}

/// The client of one app, signed in or not. A 401 renews the tokens once and repeats the call; if renewing fails,
/// the phone is signed out and [signedOut] tells the app (docs/05-mobile.md: "renews it once").
class ThiyabiSession {
  ThiyabiSession({
    required String baseUrl,
    required this.store,
    HttpClientAdapter? adapter,
  }) {
    Dio client() {
      final dio = Dio(
        BaseOptions(
          baseUrl: baseUrl,
          // Phones in Nouakchott lose the network often: give a slow answer time, not a slow connection.
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 20),
        ),
      );
      if (adapter != null) dio.httpClientAdapter = adapter;
      return dio;
    }

    final dio = client();
    api = ThiyabiApi(dio: dio, interceptors: [_Tokens(this, dio)]);
    // Renewal goes around the token interceptor, so a refused renewal cannot wait on itself.
    _renewal = ThiyabiApi(dio: client(), interceptors: const []);
  }

  late final ThiyabiApi api;
  late final ThiyabiApi _renewal;
  final TokenStore store;
  final _signedOut = StreamController<void>.broadcast();
  Future<StoredTokens?>? _renewing;

  Stream<void> get signedOut => _signedOut.stream;

  Future<bool> get isSignedIn async => await store.read() != null;

  /// Keeps the tokens of a successful sign-in or sign-up.
  Future<void> begin(Tokens tokens) => store.write(
    StoredTokens(access: tokens.accessToken, refresh: tokens.refreshToken),
  );

  /// Signs this phone out on the server if it can, and here in any case.
  Future<void> end() async {
    try {
      if (await isSignedIn) await api.getSignInApi().logout();
    } on DioException {
      // Offline or already expired: the phone forgets the tokens anyway.
    }
    await store.clear();
    _signedOut.add(null);
  }

  /// One renewal at a time, however many calls failed together.
  Future<StoredTokens?> _renew() =>
      _renewing ??= _doRenew().whenComplete(() => _renewing = null);

  Future<StoredTokens?> _doRenew() async {
    final current = await store.read();
    if (current == null) return null;
    try {
      final response = await _renewal.getSignInApi().refreshTokens(
        refresh: Refresh(refreshToken: current.refresh),
      );
      final tokens = response.data!;
      final next = StoredTokens(
        access: tokens.accessToken,
        refresh: tokens.refreshToken,
      );
      await store.write(next);
      return next;
    } on DioException catch (e) {
      if (e.response == null) {
        return null; // offline: keep the tokens and try again later
      }
      await store.clear();
      _signedOut.add(null);
      return null;
    }
  }
}

class _Tokens extends Interceptor {
  _Tokens(this.session, this.dio);

  final ThiyabiSession session;
  final Dio dio;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final tokens = await session.store.read();
    if (tokens != null) {
      options.headers['Authorization'] = 'Bearer ${tokens.access}';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    if (err.response?.statusCode != 401 || options.extra['renewed'] == true) {
      return handler.next(err);
    }
    final renewed = await session._renew();
    if (renewed == null) return handler.next(err);
    try {
      options
        ..headers['Authorization'] = 'Bearer ${renewed.access}'
        ..extra['renewed'] = true;
      handler.resolve(await dio.fetch<dynamic>(options));
    } on DioException catch (e) {
      handler.next(e);
    }
  }
}

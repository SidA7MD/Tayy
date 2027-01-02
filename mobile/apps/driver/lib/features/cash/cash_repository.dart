import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thiyabi_api/session/session.dart';
import 'package:thiyabi_api/thiyabi_api.dart';

import '../../providers.dart';

/// The only one that asks the API about the cash and the past days. Every error comes out as an [ApiProblem].
class CashRepository {
  const CashRepository(this._session);

  final ThiyabiSession _session;

  DriverApi get _api => _session.api.getDriverApi();

  Future<T> _ask<T>(Future<Response<T>> call) async {
    try {
      return (await call).data as T;
    } catch (error) {
      throw ApiProblem.from(error);
    }
  }

  Future<CashStatement> cash() => _ask(_api.getCash());

  Future<List<Handover>> handovers() => _ask(_api.listMyHandovers());

  /// The same [key] sent again gets the first answer: a lost network never hands the cash over twice.
  Future<Handover> handOver(int declared, String key) => _ask(
    _api.declareHandover(
      idempotencyKey: key,
      handoverInput: HandoverInput(declared: declared),
    ),
  );

  Future<DriverHistory> history(String month) =>
      _ask(_api.getDriverHistory(month: month));
}

final cashRepositoryProvider = Provider<CashRepository>(
  (ref) => CashRepository(ref.watch(sessionProvider)),
);

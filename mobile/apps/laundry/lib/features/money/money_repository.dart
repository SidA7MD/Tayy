import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thiyabi_api/session/session.dart';
import 'package:thiyabi_api/thiyabi_api.dart';

import '../../providers.dart';

/// The only one that asks the API what the laundry has earned. Every error comes out as an [ApiProblem].
class MoneyRepository {
  const MoneyRepository(this._session);

  final ThiyabiSession _session;

  LaundryApi get _api => _session.api.getLaundryApi();

  Future<T> _ask<T>(Future<Response<T>> call) async {
    try {
      return (await call).data as T;
    } catch (error) {
      throw ApiProblem.from(error);
    }
  }

  Future<Earnings> earnings() => _ask(_api.getEarnings());

  Future<PayoutPage> payouts({String? cursor}) =>
      _ask(_api.listPayouts(cursor: cursor));

  Future<List<LaundryHistoryItem>> payoutOrders(String id) =>
      _ask(_api.listPayoutOrders(payoutId: id));

  /// A month such as 2026-12, or every month when [search] has digits.
  Future<LaundryHistory> history({
    String? month,
    String? search,
    String? cursor,
  }) => _ask(_api.listLaundryHistory(month: month, q: search, cursor: cursor));

  Future<LaundryJob> job(String id) => _ask(_api.getJob(orderId: id));
}

final moneyRepositoryProvider = Provider<MoneyRepository>(
  (ref) => MoneyRepository(ref.watch(sessionProvider)),
);

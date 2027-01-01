import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thiyabi_api/session/session.dart';
import 'package:thiyabi_api/thiyabi_api.dart';

import 'money_repository.dart';

/// What the page of the money shows: what waits, and the payouts read so far, the last first.
class Money {
  const Money({
    required this.earnings,
    required this.payouts,
    required this.next,
  });

  final Earnings earnings;
  final List<Payout> payouts;

  /// Null once every payout is here.
  final String? next;
}

class MoneyController extends AsyncNotifier<Money> {
  bool _loading = false;

  @override
  Future<Money> build() async {
    final repository = ref.watch(moneyRepositoryProvider);
    final earnings = await repository.earnings();
    final page = await repository.payouts();
    return Money(
      earnings: earnings,
      payouts: page.items,
      next: page.nextCursor,
    );
  }

  /// Adds the next payouts. Answers the API's code when it fails, and keeps what is already shown.
  Future<String?> more() async {
    final shown = state.value;
    if (shown == null || shown.next == null || _loading) return null;
    _loading = true;
    try {
      final page = await ref
          .read(moneyRepositoryProvider)
          .payouts(cursor: shown.next);
      if (!ref.mounted) return null;
      state = AsyncData(
        Money(
          earnings: shown.earnings,
          payouts: [...shown.payouts, ...page.items],
          next: page.nextCursor,
        ),
      );
      return null;
    } catch (error) {
      return ApiProblem.from(error).code;
    } finally {
      _loading = false;
    }
  }
}

final moneyProvider = AsyncNotifierProvider.autoDispose<MoneyController, Money>(
  MoneyController.new,
  retry: (_, _) => null, // the screen has its own "try again"
);

final payoutOrdersProvider = FutureProvider.autoDispose
    .family<List<LaundryHistoryItem>, String>(
      (ref, id) => ref.watch(moneyRepositoryProvider).payoutOrders(id),
      retry: (_, _) => null,
    );

/// A month, or a part of an order number. With digits to look for, the month does not count.
typedef HistoryQuery = ({String month, String search});

class HistoryController extends AsyncNotifier<LaundryHistory> {
  HistoryController(this.query);

  final HistoryQuery query;
  bool _loading = false;

  Future<LaundryHistory> _ask([String? cursor]) => ref
      .read(moneyRepositoryProvider)
      .history(
        month: query.search.isEmpty ? query.month : null,
        search: query.search.isEmpty ? null : query.search,
        cursor: cursor,
      );

  @override
  Future<LaundryHistory> build() => _ask();

  Future<String?> more() async {
    final shown = state.value;
    if (shown == null || shown.nextCursor == null || _loading) return null;
    _loading = true;
    try {
      final page = await _ask(shown.nextCursor);
      if (!ref.mounted) return null;
      state = AsyncData(
        LaundryHistory(
          month: page.month,
          orders: page.orders,
          pieces: page.pieces,
          amount: page.amount,
          items: [...shown.items, ...page.items],
          nextCursor: page.nextCursor,
        ),
      );
      return null;
    } catch (error) {
      return ApiProblem.from(error).code;
    } finally {
      _loading = false;
    }
  }
}

final historyProvider = AsyncNotifierProvider.autoDispose
    .family<HistoryController, LaundryHistory, HistoryQuery>(
      HistoryController.new,
      retry: (_, _) => null,
    );

/// A finished job with its count, read again from the API: the list of the jobs only keeps the open ones.
final pastJobProvider = FutureProvider.autoDispose.family<LaundryJob, String>(
  (ref, id) => ref.watch(moneyRepositoryProvider).job(id),
  retry: (_, _) => null,
);

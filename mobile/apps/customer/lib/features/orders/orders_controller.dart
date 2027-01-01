import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thiyabi_api/session/session.dart';
import 'package:thiyabi_api/thiyabi_api.dart';

import 'orders_repository.dart';

/// The orders read so far, newest first. [next] is null once everything is here.
class OrderList {
  const OrderList({required this.items, required this.next});

  final List<OrderSummary> items;
  final String? next;
}

class OrdersController extends AsyncNotifier<OrderList> {
  bool _loading = false;

  @override
  Future<OrderList> build() async {
    final page = await ref.watch(ordersRepositoryProvider).orders();
    return OrderList(items: page.items, next: page.nextCursor);
  }

  /// Adds the next page. Answers the API's code when it fails, and keeps what is already shown.
  Future<String?> more() async {
    final shown = state.value;
    if (shown == null || shown.next == null || _loading) return null;
    _loading = true;
    try {
      final page = await ref
          .read(ordersRepositoryProvider)
          .orders(cursor: shown.next);
      if (!ref.mounted) return null;
      state = AsyncData(
        OrderList(
          items: [...shown.items, ...page.items],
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

final ordersProvider =
    AsyncNotifierProvider.autoDispose<OrdersController, OrderList>(
      OrdersController.new,
      retry: (_, _) => null, // the screen has its own "try again"
    );

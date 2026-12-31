import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tayy_api/session/session.dart';
import 'package:tayy_api/tayy_api.dart';
import 'package:tayy_core/tayy_core.dart';

import '../home/home_controller.dart';
import 'orders_controller.dart';
import 'orders_repository.dart';

/// One order on screen.
class OrderController extends AsyncNotifier<CustomerOrder> {
  OrderController(this.orderId);

  final String orderId;
  final _keys = <String, String>{};

  @override
  Future<CustomerOrder> build() =>
      ref.watch(ordersRepositoryProvider).order(orderId);

  /// Cancels, then shows the order as the API returned it. Answers the API's code when it refuses, else null.
  Future<String?> cancel(String reason) async {
    try {
      final cancelled = await ref
          .read(ordersRepositoryProvider)
          .cancel(
            orderId,
            reason: reason,
            key: _keys.putIfAbsent(reason, newIdempotencyKey),
          );
      if (!ref.mounted) return null;
      state = AsyncData(cancelled);
      ref
        ..invalidate(homeProvider)
        ..invalidate(ordersProvider);
      return null;
    } catch (error) {
      return ApiProblem.from(error).code;
    }
  }
}

final orderProvider = AsyncNotifierProvider.autoDispose
    .family<OrderController, CustomerOrder, String>(
      OrderController.new,
      retry: (_, _) => null, // the screen has its own "try again"
    );

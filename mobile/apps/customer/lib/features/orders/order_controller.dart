import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thiyabi_api/session/session.dart';
import 'package:thiyabi_api/thiyabi_api.dart';
import 'package:thiyabi_core/thiyabi_core.dart';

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
  Future<String?> cancel(String reason) => _write(
    () => ref
        .read(ordersRepositoryProvider)
        .cancel(
          orderId,
          reason: reason,
          key: _keys.putIfAbsent(reason, newIdempotencyKey),
        ),
  );

  /// Moves the pickup or changes the address, until the driver sets off. Same answer as [cancel].
  Future<String?> change(OrderChange change) =>
      _write(() => ref.read(ordersRepositoryProvider).change(orderId, change));

  Future<String?> _write(Future<CustomerOrder> Function() send) async {
    try {
      final order = await send();
      if (!ref.mounted) return null;
      state = AsyncData(order);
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

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thiyabi_api/session/session.dart';
import 'package:thiyabi_api/thiyabi_api.dart';

import '../../providers.dart';

/// The only one that asks the API about orders and the home screen.
class OrdersRepository {
  const OrdersRepository(this._session);

  final ThiyabiSession _session;

  Future<Home> home() async =>
      (await _session.api.getCustomerAccountApi().getHome()).data!;

  /// Newest first. [cursor] comes from the page before.
  Future<OrderSummaryPage> orders({String? cursor}) async =>
      (await _session.api.getCustomerOrdersApi().listOrders(cursor: cursor))
          .data!;

  Future<CustomerOrder> order(String id) async =>
      (await _session.api.getCustomerOrdersApi().getOrder(orderId: id)).data!;

  /// Sending the same change twice changes nothing more, so it needs no key.
  Future<CustomerOrder> change(String id, OrderChange change) async =>
      (await _session.api.getCustomerOrdersApi().changeOrder(
        orderId: id,
        orderChange: change,
      )).data!;

  /// The same [key] sent again gets the first answer: a lost network never cancels twice.
  Future<CustomerOrder> cancel(
    String id, {
    required String reason,
    required String key,
  }) async => (await _session.api.getCustomerOrdersApi().cancelOrder(
    orderId: id,
    idempotencyKey: key,
    reason: Reason(reason: reason),
  )).data!;

  /// The passcode goes through once and is kept nowhere. The same [key] sent again gets the first answer.
  Future<Payment> pay(
    String id, {
    required String phone,
    required String passcode,
    required String key,
  }) async => (await _session.api.getCustomerOrdersApi().payWithBankily(
    orderId: id,
    idempotencyKey: key,
    bankilyPayInput: BankilyPayInput(payerPhone: phone, passcode: passcode),
  )).data!;

  Future<Payment> payment(String id) async =>
      (await _session.api.getCustomerOrdersApi().getPayment(paymentId: id))
          .data!;
}

final ordersRepositoryProvider = Provider<OrdersRepository>(
  (ref) => OrdersRepository(ref.watch(sessionProvider)),
);

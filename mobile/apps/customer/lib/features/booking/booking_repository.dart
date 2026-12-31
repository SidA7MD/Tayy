import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tayy_api/session/session.dart';
import 'package:tayy_api/tayy_api.dart';

import '../../providers.dart';

/// The only one that asks the API about windows, addresses and prices for a booking.
class BookingRepository {
  const BookingRepository(this._session);

  final TayySession _session;

  Future<List<SlotDay>> slots() async =>
      (await _session.api.getCustomerOrdersApi().listSlots()).data!;

  Future<List<Address>> addresses() async =>
      (await _session.api.getCustomerAccountApi().listAddresses()).data!;

  Future<Price> quote(List<ItemInput> items) async =>
      (await _session.api.getCustomerOrdersApi().quote(
        quoteInput: QuoteInput(items: items),
      )).data!;

  /// The same [key] sent again gets the first answer: a lost network never books twice.
  Future<CustomerOrder> book(OrderInput order, {required String key}) async =>
      (await _session.api.getCustomerOrdersApi().createOrder(
        idempotencyKey: key,
        orderInput: order,
      )).data!;
}

final bookingRepositoryProvider = Provider<BookingRepository>(
  (ref) => BookingRepository(ref.watch(sessionProvider)),
);

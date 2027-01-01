import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thiyabi_api/session/session.dart';
import 'package:thiyabi_api/thiyabi_api.dart';

import '../../providers.dart';

/// The only one that asks the API about windows and prices for a booking.
class BookingRepository {
  const BookingRepository(this._session);

  final ThiyabiSession _session;

  Future<List<SlotDay>> slots() async =>
      (await _session.api.getCustomerOrdersApi().listSlots()).data!;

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

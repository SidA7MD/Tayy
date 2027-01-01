import 'dart:convert';

import 'package:thiyabi_api/thiyabi_api.dart';
import 'package:thiyabi_core/thiyabi_core.dart';

enum BookingStep { bags, slot, address, review }

/// What someone has chosen so far. Saved on the phone after each choice, so closing the app loses nothing.
class BookingDraft {
  const BookingDraft({
    required this.key,
    this.step = BookingStep.bags,
    this.bags = 1,
    this.separateWhites = false,
    this.lightStarch = false,
    this.pieces = const {},
    this.slot,
    this.addressId,
    this.driverNote,
    this.payment = OrderInputPaymentMethodEnum.cash,
  });

  factory BookingDraft.fresh() => BookingDraft(key: newIdempotencyKey());

  /// Sent with the order. It changes with every choice: the same key means "the same order again" (docs/03-api.md).
  final String key;
  final BookingStep step;
  final int bags;
  final bool separateWhites;
  final bool lightStarch;

  /// How many of each kind, by category id. Empty when the customer did not count.
  final Map<String, int> pieces;
  final Slot? slot;

  /// Null: the default address.
  final String? addressId;

  /// For this order only. Null: the note of the address; empty: no note.
  final String? driverNote;
  final OrderInputPaymentMethodEnum payment;

  List<ItemInput> get items => [
    for (final MapEntry(:key, :value) in pieces.entries)
      if (value > 0) ItemInput(categoryId: key, quantity: value),
  ];

  BookingDraft at(BookingStep step) => _copy(key: key, step: step);

  BookingDraft choose({
    int? bags,
    bool? separateWhites,
    bool? lightStarch,
    Map<String, int>? pieces,
    Slot? slot,
    String? driverNote,
    OrderInputPaymentMethodEnum? payment,
  }) => _copy(
    key: newIdempotencyKey(),
    bags: bags,
    separateWhites: separateWhites,
    lightStarch: lightStarch,
    pieces: pieces,
    slot: slot,
    driverNote: driverNote,
    payment: payment,
  );

  /// Another door has another note.
  BookingDraft chooseAddress(String id) => BookingDraft(
    key: newIdempotencyKey(),
    step: step,
    bags: bags,
    separateWhites: separateWhites,
    lightStarch: lightStarch,
    pieces: pieces,
    slot: slot,
    addressId: id,
    payment: payment,
  );

  BookingDraft withoutSlot() => BookingDraft(
    key: newIdempotencyKey(),
    step: step,
    bags: bags,
    separateWhites: separateWhites,
    lightStarch: lightStarch,
    pieces: pieces,
    addressId: addressId,
    driverNote: driverNote,
    payment: payment,
  );

  BookingDraft _copy({
    required String key,
    BookingStep? step,
    int? bags,
    bool? separateWhites,
    bool? lightStarch,
    Map<String, int>? pieces,
    Slot? slot,
    String? driverNote,
    OrderInputPaymentMethodEnum? payment,
  }) => BookingDraft(
    key: key,
    step: step ?? this.step,
    bags: bags ?? this.bags,
    separateWhites: separateWhites ?? this.separateWhites,
    lightStarch: lightStarch ?? this.lightStarch,
    pieces: pieces ?? this.pieces,
    slot: slot ?? this.slot,
    addressId: addressId,
    driverNote: driverNote ?? this.driverNote,
    payment: payment ?? this.payment,
  );

  String toJson() => jsonEncode({
    'key': key,
    'step': step.name,
    'bags': bags,
    'separateWhites': separateWhites,
    'lightStarch': lightStarch,
    'pieces': pieces,
    'slot': slot?.toJson(),
    'addressId': addressId,
    'driverNote': driverNote,
    'payment': payment.value,
  });

  /// The saved booking, or a fresh one when there is none or another version of the app wrote it. A window that has
  /// started is forgotten, and only that step is asked again.
  static BookingDraft restore(String? json, DateTime now) {
    if (json == null) return BookingDraft.fresh();
    try {
      final saved = jsonDecode(json) as Map<String, dynamic>;
      final slot = saved['slot'] as Map<String, dynamic>?;
      final draft = BookingDraft(
        key: saved['key'] as String,
        step: BookingStep.values.byName(saved['step'] as String),
        bags: saved['bags'] as int,
        separateWhites: saved['separateWhites'] as bool,
        lightStarch: saved['lightStarch'] as bool,
        pieces: (saved['pieces'] as Map<String, dynamic>).cast<String, int>(),
        slot: slot == null ? null : Slot.fromJson(slot),
        addressId: saved['addressId'] as String?,
        driverNote: saved['driverNote'] as String?,
        payment: OrderInputPaymentMethodEnum.values.firstWhere(
          (method) => method.value == saved['payment'],
        ),
      );
      if (draft.slot?.from.isAfter(now) ?? false) return draft;
      final open = draft.withoutSlot();
      return draft.step.index > BookingStep.slot.index
          ? open.at(BookingStep.slot)
          : open;
    } catch (_) {
      return BookingDraft.fresh();
    }
  }
}

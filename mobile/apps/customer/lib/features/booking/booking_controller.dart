import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tayy_api/session/session.dart';
import 'package:tayy_api/tayy_api.dart';

import '../../providers.dart';
import '../home/home_controller.dart';
import '../orders/orders_controller.dart';
import 'booking_draft.dart';
import 'booking_repository.dart';

/// One booking on screen: the draft, and the order once the API has accepted it.
class Booking {
  const Booking({
    required this.draft,
    this.fromReview = false,
    this.busy = false,
    this.error,
    this.order,
  });

  final BookingDraft draft;

  /// The step was opened from the review, so going on or back returns there.
  final bool fromReview;
  final bool busy;

  /// The API's code of the last refusal, translated by the screen.
  final String? error;
  final CustomerOrder? order;
}

class BookingController extends AsyncNotifier<Booking> {
  @override
  Future<Booking> build() async {
    final saved = await ref.watch(preferencesProvider).bookingDraft();
    return Booking(
      draft: BookingDraft.restore(saved, ref.read(clockProvider)()),
    );
  }

  Booking get _now => state.requireValue;

  void _show(BookingDraft draft, {bool fromReview = false, String? error}) {
    state = AsyncData(
      Booking(draft: draft, fromReview: fromReview, error: error),
    );
    ref.read(preferencesProvider).setBookingDraft(draft.toJson()).ignore();
  }

  void choose(BookingDraft Function(BookingDraft draft) change) {
    if (_now.busy) return;
    _show(change(_now.draft), fromReview: _now.fromReview);
  }

  void next() {
    final draft = _now.draft;
    _show(
      draft.at(
        _now.fromReview
            ? BookingStep.review
            : BookingStep.values[draft.step.index + 1],
      ),
    );
  }

  /// False on the first step: the screen closes, and the draft stays.
  bool back() {
    if (_now.busy) return true;
    final draft = _now.draft;
    if (_now.fromReview) {
      // Back without a window, after it filled up: the review would have nothing to show.
      if (draft.slot == null) return false;
      _show(draft.at(BookingStep.review));
      return true;
    }
    if (draft.step == BookingStep.bags) return false;
    _show(draft.at(BookingStep.values[draft.step.index - 1]));
    return true;
  }

  /// "Changer" on the review.
  void edit(BookingStep step) {
    if (!_now.busy) _show(_now.draft.at(step), fromReview: true);
  }

  Future<void> confirm(Address address) async {
    if (_now.busy) return;
    final draft = _now.draft;
    state = AsyncData(Booking(draft: draft, busy: true));
    try {
      final order = await ref
          .read(bookingRepositoryProvider)
          .book(
            OrderInput(
              slotId: draft.slot!.id,
              addressId: address.id,
              bags: draft.bags,
              estimate: draft.items.isEmpty ? null : draft.items,
              separateWhites: draft.separateWhites,
              lightStarch: draft.lightStarch,
              driverNote: draft.driverNote?.trim(),
              paymentMethod: draft.payment,
            ),
            key: draft.key,
          );
      await ref.read(preferencesProvider).setBookingDraft(null);
      if (!ref.mounted) return;
      state = AsyncData(Booking(draft: draft, order: order));
      ref
        ..invalidate(homeProvider)
        ..invalidate(ordersProvider);
    } catch (error) {
      if (ref.mounted) _refused(draft, ApiProblem.from(error).code);
    }
  }

  /// Only the step that is wrong is asked again; every other choice stays.
  void _refused(BookingDraft draft, String code) {
    switch (code) {
      case 'slot_full' || 'slot_closed':
        ref.invalidate(slotsProvider);
        _show(
          draft.withoutSlot().at(BookingStep.slot),
          fromReview: true,
          error: code,
        );
      case 'zone_closed':
        _show(draft.at(BookingStep.address), fromReview: true, error: code);
      default:
        _show(draft, error: code);
    }
  }
}

final bookingProvider =
    AsyncNotifierProvider.autoDispose<BookingController, Booking>(
      BookingController.new,
      retry: (_, _) => null, // the screen has its own "try again"
    );

/// The windows of today and the next days, full and past ones too.
final slotsProvider = FutureProvider.autoDispose<List<SlotDay>>(
  (ref) => ref.watch(bookingRepositoryProvider).slots(),
  retry: (_, _) => null,
);

/// The saved addresses, the default one first.
final addressesProvider = FutureProvider.autoDispose<List<Address>>(
  (ref) => ref.watch(bookingRepositoryProvider).addresses(),
  retry: (_, _) => null,
);

/// The amount to show: never the old one while a new count is asked, or after it failed.
Price? priceOf(AsyncValue<Price?> quote) =>
    quote.isLoading || quote.hasError ? null : quote.value;

/// What the pieces would cost, calculated by the API. Null without pieces. Asked again shortly after the last tap,
/// not at each one.
class QuoteController extends AsyncNotifier<Price?> {
  @override
  Future<Price?> build() async {
    // As text, because two equal maps are two different values.
    final counted = ref.watch(
      bookingProvider.select((booking) {
        final items = booking.value?.draft.items ?? const <ItemInput>[];
        return items.map((i) => '${i.categoryId} ${i.quantity}').join(',');
      }),
    );
    if (counted.isEmpty) return null;
    final asked = Completer<void>();
    final timer = Timer(const Duration(milliseconds: 300), asked.complete);
    ref.onDispose(timer.cancel);
    await asked.future;
    return ref
        .read(bookingRepositoryProvider)
        .quote(ref.read(bookingProvider).requireValue.draft.items);
  }
}

final quoteProvider =
    AsyncNotifierProvider.autoDispose<QuoteController, Price?>(
      QuoteController.new,
      retry: (_, _) => null,
    );

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:thiyabi_api/thiyabi_api.dart';
import 'package:thiyabi_core/thiyabi_core.dart';
import 'package:thiyabi_ui/thiyabi_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../words.dart';
import '../addresses/addresses_controller.dart';
import '../home/home_controller.dart';
import '../orders/price_lines.dart';
import '../start/start_views.dart';
import 'booking_controller.dart';
import 'booking_draft.dart';
import 'pickers.dart';

/// Screens 5 to 9: bags, window, address, review, then the confirmation. The draft says which one is open.
class BookingView extends ConsumerWidget {
  const BookingView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = L10n.of(context);
    void close() => context.canPop() ? context.pop() : context.go('/');
    // Kept through every step, so the review shows the amount at once.
    ref.listen(quoteProvider, (_, _) {});

    return switch (ref.watch(bookingProvider)) {
      AsyncValue(value: final booking?) => PopScope(
        // Android's own back button goes back one step, like the round one.
        canPop: false,
        onPopInvokedWithResult: (popped, _) {
          if (popped) return;
          if (booking.order != null ||
              !ref.read(bookingProvider.notifier).back()) {
            close();
          }
        },
        child: booking.order != null
            ? _Booked(order: booking.order!)
            : switch (booking.draft.step) {
                BookingStep.bags => _Bags(booking: booking, onClose: close),
                BookingStep.slot => _Window(booking: booking, onClose: close),
                BookingStep.address => _Address(
                  booking: booking,
                  onClose: close,
                ),
                BookingStep.review => _Review(booking: booking, onClose: close),
              },
      ),
      AsyncError() => MessageScreen(
        title: t.errorTitle,
        body: t.errorBody,
        action: (
          label: t.retry,
          onPressed: () => ref.invalidate(bookingProvider),
        ),
      ),
      _ => const Scaffold(body: Center(child: CircularProgressIndicator())),
    };
  }
}

/// The frame of the four steps.
class _Step extends ConsumerWidget {
  const _Step({
    required this.booking,
    required this.onClose,
    required this.title,
    required this.child,
    required this.bottom,
    this.subtitle,
  });

  final Booking booking;
  final VoidCallback onClose;
  final String title;
  final String? subtitle;
  final Widget child;
  final Widget bottom;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = L10n.of(context);
    final step = booking.draft.step;
    return ThiyabiScreen(
      // A new step starts at its top, not where the last one was scrolled to.
      key: ValueKey(step),
      header: ThiyabiStepHeader(
        title: title,
        subtitle: subtitle,
        step: t.stepOf(step.index + 1, BookingStep.values.length),
        back: (
          label: t.goBack,
          onPressed: () {
            if (!ref.read(bookingProvider.notifier).back()) onClose();
          },
        ),
      ),
      bottom: bottom,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (booking.error case final code?) ...[
            Semantics(
              liveRegion: true,
              child: Text(
                refusal(t, code),
                style: thiyabiText(
                  14,
                  FontWeight.w600,
                  color: ThiyabiColors.error,
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
          child,
        ],
      ),
    );
  }
}

/// Screen 5, الأكياس: the bags, the two washing choices, then the count for whoever wants a price now.
class _Bags extends ConsumerWidget {
  const _Bags({required this.booking, required this.onClose});

  final Booking booking;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = L10n.of(context);
    final locale = localeOf(t);
    final draft = booking.draft;
    final controller = ref.read(bookingProvider.notifier);
    final quote = ref.watch(quoteProvider);
    final price = priceOf(quote);
    // Home loaded them already; without them the booking goes on, without an estimate.
    final categories =
        ref.watch(homeProvider).value?.categories ?? const <Category>[];
    return _Step(
      booking: booking,
      onClose: onClose,
      title: t.bagsTitle,
      subtitle: t.bagsSubtitle,
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (draft.items.isNotEmpty) ...[
            Row(
              children: [
                Expanded(
                  child: Text(t.estimatedAmount, style: ThiyabiText.second),
                ),
                Text(
                  price != null
                      ? formatMoney(price.total, locale)
                      : quote.isLoading
                      ? '…'
                      : '–',
                  style: thiyabiText(20, FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
          ThiyabiButton(label: t.continueButton, onPressed: controller.next),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ThiyabiCard(
            child: ThiyabiCounter(
              emphasis: true,
              value: draft.bags,
              min: 1,
              max: 20,
              caption: t.bagsCaption(draft.bags),
              lessLabel: t.oneLess(t.bagsWord),
              moreLabel: t.oneMore(t.bagsWord),
              onChanged: (n) => controller.choose((d) => d.choose(bags: n)),
            ),
          ),
          const SizedBox(height: 20),
          Text(t.washing, style: ThiyabiText.name),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: ThiyabiToggle(
                  label: t.separateWhites,
                  on: draft.separateWhites,
                  onChanged: (on) =>
                      controller.choose((d) => d.choose(separateWhites: on)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ThiyabiToggle(
                  label: t.lightStarch,
                  on: draft.lightStarch,
                  onChanged: (on) =>
                      controller.choose((d) => d.choose(lightStarch: on)),
                ),
              ),
            ],
          ),
          if (categories.isNotEmpty) ...[
            const SizedBox(height: 20),
            Text(t.estimateTitle, style: ThiyabiText.name),
            Text(t.estimateHint, style: ThiyabiText.second),
            const SizedBox(height: 10),
          ],
          for (final category in categories) ...[
            ThiyabiRow(
              icon: garmentIcon(category.icon).$1,
              tone: garmentIcon(category.icon).$2,
              title: nameOf(t, category.name),
              second: formatMoney(category.price, locale),
              trailing: ThiyabiCounter(
                value: draft.pieces[category.id] ?? 0,
                lessLabel: t.oneLess(nameOf(t, category.name)),
                moreLabel: t.oneMore(nameOf(t, category.name)),
                onChanged: (n) => controller.choose(
                  (d) => d.choose(pieces: {...d.pieces, category.id: n}),
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

/// Screen 6, الموعد.
class _Window extends ConsumerWidget {
  const _Window({required this.booking, required this.onClose});

  final Booking booking;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = L10n.of(context);
    final slot = booking.draft.slot;
    final controller = ref.read(bookingProvider.notifier);
    return _Step(
      booking: booking,
      onClose: onClose,
      title: t.slotTitle,
      subtitle: monthsOf(t, ref.watch(slotsProvider).value ?? const []),
      bottom: ThiyabiButton(
        label: t.continueButton,
        onPressed: slot == null ? null : controller.next,
      ),
      child: SlotPicker(
        selected: slot,
        onSelect: (slot) => controller.choose((d) => d.choose(slot: slot)),
      ),
    );
  }
}

/// Screen 7, العنوان. The map takes the place of the title when the app has one.
class _Address extends ConsumerWidget {
  const _Address({required this.booking, required this.onClose});

  final Booking booking;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = L10n.of(context);
    final draft = booking.draft;
    final controller = ref.read(bookingProvider.notifier);
    final address = addressOf(
      ref.watch(addressesProvider).value,
      draft.addressId,
    );
    return _Step(
      booking: booking,
      onClose: onClose,
      title: t.addressTitle,
      bottom: ThiyabiButton(
        label: t.useAddress,
        onPressed: address == null || !address.zone.isOpen
            ? null
            : controller.next,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AddressPicker(
            selected: address,
            onSelect: (address) {
              if (address.id != draft.addressId) {
                controller.choose((d) => d.chooseAddress(address.id));
              }
            },
          ),
          ThiyabiButton.outline(
            label: '+ ${t.addAddress}',
            onPressed: () async {
              final added = await context.push<String>('/addresses/new');
              if (added != null) {
                controller.choose((d) => d.chooseAddress(added));
              }
            },
          ),
          if (address != null) ...[
            const SizedBox(height: 16),
            _DriverNote(
              // Another address brings its own note.
              key: ValueKey(address.id),
              initial: draft.driverNote ?? address.driverNote ?? '',
              onChanged: (note) =>
                  controller.choose((d) => d.choose(driverNote: note)),
            ),
          ],
        ],
      ),
    );
  }
}

class _DriverNote extends StatefulWidget {
  const _DriverNote({
    super.key,
    required this.initial,
    required this.onChanged,
  });

  final String initial;
  final ValueChanged<String> onChanged;

  @override
  State<_DriverNote> createState() => _DriverNoteState();
}

class _DriverNoteState extends State<_DriverNote> {
  late final _text = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ThiyabiField(
    label: L10n.of(context).driverNote,
    controller: _text,
    maxLength: 200,
    onChanged: widget.onChanged,
  );
}

/// Screen 8, ملخص الطلب: each line opens its step, which comes straight back here.
class _Review extends ConsumerWidget {
  const _Review({required this.booking, required this.onClose});

  final Booking booking;
  final VoidCallback onClose;

  Future<void> _choosePayment(BuildContext context, WidgetRef ref) async {
    final t = L10n.of(context);
    final method = await showDialog<OrderInputPaymentMethodEnum>(
      context: context,
      builder: (context) => SimpleDialog(
        backgroundColor: ThiyabiColors.card,
        title: Text(t.payTitle, style: ThiyabiText.name),
        children: [
          for (final method in const [
            OrderInputPaymentMethodEnum.cash,
            OrderInputPaymentMethodEnum.bankily,
          ])
            SimpleDialogOption(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              onPressed: () => Navigator.of(context).pop(method),
              child: Text(_paymentOf(t, method), style: ThiyabiText.body),
            ),
        ],
      ),
    );
    if (method == null || !context.mounted) return;
    ref.read(bookingProvider.notifier).choose((d) => d.choose(payment: method));
  }

  static String _paymentOf(L10n t, OrderInputPaymentMethodEnum method) =>
      method == OrderInputPaymentMethodEnum.bankily ? t.payBankily : t.payCash;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = L10n.of(context);
    final now = ref.watch(clockProvider)();
    final draft = booking.draft;
    final controller = ref.read(bookingProvider.notifier);
    final addresses = ref.watch(addressesProvider);
    final address = addressOf(addresses.value, draft.addressId);
    final slot = draft.slot;
    final price = priceOf(ref.watch(quoteProvider));
    final change = Text(t.change, style: ThiyabiText.second);
    final washing = [
      if (draft.separateWhites) t.separateWhites,
      if (draft.lightStarch) t.lightStarch,
    ];
    return _Step(
      booking: booking,
      onClose: onClose,
      title: t.reviewTitle,
      bottom: ThiyabiButton(
        label: t.confirmOrder,
        onPressed: booking.busy || address == null || slot == null
            ? null
            : () => controller.confirm(address),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (slot != null)
            ThiyabiRow(
              icon: ThiyabiIcons.clock,
              tone: BadgeTone.amber,
              title: windowOf(t, slot, now),
              second: t.comingBack(beforeOf(t, slot.returnBy, now)),
              trailing: change,
              onTap: () => controller.edit(BookingStep.slot),
            ),
          const SizedBox(height: 10),
          if (address != null)
            ThiyabiRow(
              icon: ThiyabiIcons.mapPin,
              tone: BadgeTone.orange,
              title: address.label,
              second: address.line,
              trailing: change,
              onTap: () => controller.edit(BookingStep.address),
            )
          else if (addresses.hasError)
            ThiyabiButton.outline(
              label: t.retry,
              onPressed: () => ref.invalidate(addressesProvider),
            ),
          const SizedBox(height: 10),
          ThiyabiRow(
            icon: ThiyabiIcons.cash,
            tone: BadgeTone.blue,
            title: t.payOnReturn,
            second: _paymentOf(t, draft.payment),
            trailing: change,
            onTap: () => _choosePayment(context, ref),
          ),
          const SizedBox(height: 10),
          ThiyabiCard(
            onTap: () => controller.edit(BookingStep.bags),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        loadOf(t, draft.bags, price?.pieces),
                        style: ThiyabiText.name,
                      ),
                    ),
                    change,
                  ],
                ),
                if (washing.isNotEmpty)
                  Text(washing.join(' · '), style: ThiyabiText.second),
                if (price != null) ...[
                  const SizedBox(height: 8),
                  PriceLines(price: price, totalLabel: t.estimatedAmount),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            draft.items.isEmpty ? t.priceAfterCount : t.finalAfterCount,
            style: ThiyabiText.second,
          ),
        ],
      ),
    );
  }
}

/// Screen 9, تأكيد الطلب.
class _Booked extends ConsumerWidget {
  const _Booked({required this.order});

  final CustomerOrder order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = L10n.of(context);
    final now = ref.watch(clockProvider)();
    return ThiyabiScreen(
      header: SizedBox(
        width: double.infinity,
        child: Column(
          children: [
            const SizedBox(height: 24),
            Container(
              width: 64,
              height: 64,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: ThiyabiColors.amber,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                ThiyabiIcons.check,
                size: 32,
                color: ThiyabiColors.navy,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              t.bookedTitle,
              textAlign: TextAlign.center,
              style: thiyabiText(24, FontWeight.w700, color: Colors.white),
            ),
            const SizedBox(height: 4),
            Text(
              t.orderNumber(isolate(order.code)),
              style: thiyabiText(
                13,
                FontWeight.w400,
                color: ThiyabiColors.onNavy,
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ThiyabiButton(
            label: t.followOrder,
            onPressed: () => context.pushReplacement('/orders/${order.id}'),
          ),
          const SizedBox(height: 10),
          ThiyabiButton.outline(
            label: t.backHome,
            onPressed: () => context.go('/'),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ThiyabiRow(
            icon: ThiyabiIcons.bag,
            tone: BadgeTone.amber,
            title: windowOf(t, order.pickup, now),
            second: t.pickupWord,
          ),
          const SizedBox(height: 10),
          ThiyabiRow(
            icon: ThiyabiIcons.home,
            tone: BadgeTone.green,
            title: sentence(beforeOf(t, order.returnBy, now)),
            second: t.returnWord,
          ),
          const SizedBox(height: 16),
          Text(t.bookedHint, style: ThiyabiText.second),
        ],
      ),
    );
  }
}

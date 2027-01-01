import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:thiyabi_api/session/session.dart';
import 'package:thiyabi_api/thiyabi_api.dart';
import 'package:thiyabi_core/thiyabi_core.dart';
import 'package:thiyabi_ui/thiyabi_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../words.dart';
import '../addresses/addresses_controller.dart';
import '../booking/booking_controller.dart';
import '../booking/pickers.dart';
import '../start/start_views.dart';
import 'order_controller.dart';

enum OrderPart { slot, address }

/// Another window or another address for an order that is booked, until the driver sets off.
class ChangeOrderView extends ConsumerStatefulWidget {
  const ChangeOrderView({super.key, required this.orderId, required this.part});

  final String orderId;
  final OrderPart part;

  @override
  ConsumerState<ChangeOrderView> createState() => _ChangeOrderViewState();
}

class _ChangeOrderViewState extends ConsumerState<ChangeOrderView> {
  Slot? _slot;
  String? _addressId;
  bool _busy = false;
  String? _error;

  void _close() => context.canPop()
      ? context.pop()
      : context.go('/orders/${widget.orderId}');

  Future<void> _save(OrderChange change) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final error = await ref
        .read(orderProvider(widget.orderId).notifier)
        .change(change);
    if (!mounted) return;
    if (error == null) {
      _close();
      return;
    }
    if (error == 'slot_full' || error == 'slot_closed') {
      ref.invalidate(slotsProvider);
    }
    setState(() {
      _busy = false;
      _error = error;
      _slot = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final provider = orderProvider(widget.orderId);
    return switch (ref.watch(provider)) {
      AsyncValue(value: final order?) => _screen(t, order),
      AsyncError(:final error) => MessageScreen(
        title: t.errorTitle,
        body: refusal(t, ApiProblem.from(error).code),
        action: (label: t.retry, onPressed: () => ref.invalidate(provider)),
      ),
      _ => const Scaffold(body: Center(child: CircularProgressIndicator())),
    };
  }

  Widget _screen(L10n t, CustomerOrder order) {
    final moving = widget.part == OrderPart.slot;
    final slot = _slot ?? order.pickup;
    final address = moving
        ? null
        : addressOf(
            ref.watch(addressesProvider).value,
            _addressId ?? order.address.id,
          );
    final changed = moving
        ? slot.id != order.pickup.id
        : address != null &&
              address.id != order.address.id &&
              address.zone.isOpen;
    return ThiyabiScreen(
      header: ThiyabiHeader(
        back: (label: isolate(order.code), onPressed: _close),
        title: moving ? t.slotTitle : t.addressTitle,
        subtitle: moving
            ? monthsOf(t, ref.watch(slotsProvider).value ?? const [])
            : null,
      ),
      bottom: ThiyabiButton(
        label: moving ? t.useSlot : t.useAddress,
        onPressed: _busy || !changed
            ? null
            : () => _save(
                moving
                    ? OrderChange(slotId: slot.id)
                    : OrderChange(addressId: address!.id),
              ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_error case final code?) ...[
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
          if (moving)
            SlotPicker(
              selected: slot,
              onSelect: (slot) => setState(() => _slot = slot),
            )
          else ...[
            AddressPicker(
              selected: address,
              onSelect: (address) => setState(() => _addressId = address.id),
            ),
            ThiyabiButton.outline(
              label: '+ ${t.addAddress}',
              onPressed: () async {
                final added = await context.push<String>('/addresses/new');
                if (added != null && mounted) {
                  setState(() => _addressId = added);
                }
              },
            ),
          ],
        ],
      ),
    );
  }
}

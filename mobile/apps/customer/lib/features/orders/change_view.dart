import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:thiyabi_api/session/session.dart';
import 'package:thiyabi_api/thiyabi_api.dart';
import 'package:thiyabi_core/thiyabi_core.dart';
import 'package:thiyabi_ui/thiyabi_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../words.dart';
import '../addresses/addresses_controller.dart';
import '../booking/pickers.dart';
import '../start/start_views.dart';
import 'order_controller.dart';

/// Another address for an order that is booked, until the driver sets off.
class ChangeAddressView extends ConsumerStatefulWidget {
  const ChangeAddressView({super.key, required this.orderId});

  final String orderId;

  @override
  ConsumerState<ChangeAddressView> createState() => _ChangeAddressViewState();
}

class _ChangeAddressViewState extends ConsumerState<ChangeAddressView> {
  String? _addressId;
  bool _busy = false;
  String? _error;

  void _close() => context.canPop()
      ? context.pop()
      : context.go('/orders/${widget.orderId}');

  Future<void> _save(Address address) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final error = await ref
        .read(orderProvider(widget.orderId).notifier)
        .change(OrderChange(addressId: address.id));
    if (!mounted) return;
    if (error == null) {
      _close();
      return;
    }
    setState(() {
      _busy = false;
      _error = error;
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
    final address = addressOf(
      ref.watch(addressesProvider).value,
      _addressId ?? order.address.id,
    );
    final changed =
        address != null &&
        address.id != order.address.id &&
        address.zone.isOpen;
    return ThiyabiScreen(
      header: ThiyabiHeader(
        back: (label: isolate(order.code), onPressed: _close),
        title: t.addressTitle,
      ),
      bottom: ThiyabiButton(
        label: t.useAddress,
        onPressed: _busy || !changed ? null : () => _save(address),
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
          AddressPicker(
            selected: address,
            onSelect: (address) => setState(() => _addressId = address.id),
          ),
          ThiyabiButton.outline(
            label: '+ ${t.addAddress}',
            onPressed: () async {
              final added = await context.push<String>('/addresses/new');
              if (added != null && mounted) setState(() => _addressId = added);
            },
          ),
        ],
      ),
    );
  }
}

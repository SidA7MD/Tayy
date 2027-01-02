import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thiyabi_api/session/session.dart';
import 'package:thiyabi_api/thiyabi_api.dart';
import 'package:thiyabi_ui/thiyabi_ui.dart';

import '../../l10n/app_localizations.dart';
import '../addresses/addresses_controller.dart';
import '../addresses/addresses_view.dart';

/// The chosen address, else the default one. Null without any.
Address? addressOf(List<Address>? addresses, String? id) {
  if (addresses == null || addresses.isEmpty) return null;
  for (final address in addresses) {
    if (address.id == id) return address;
  }
  return addresses.first; // the API sends the default one first
}

/// The saved addresses. One in a district that is closed stays, and says so.
class AddressPicker extends ConsumerWidget {
  const AddressPicker({
    super.key,
    required this.selected,
    required this.onSelect,
  });

  final Address? selected;
  final ValueChanged<Address> onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = L10n.of(context);
    return switch (ref.watch(addressesProvider)) {
      AsyncValue(value: final addresses?) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (addresses.isEmpty) Text(t.noAddress, style: ThiyabiText.body),
          for (final address in addresses) ...[
            ThiyabiRow(
              icon: addressIcon(address.kind).$1,
              tone: addressIcon(address.kind).$2,
              title: address.label,
              second: address.zone.isOpen ? address.line : t.error_zone_closed,
              trailing: ThiyabiRadio(selected: address.id == selected?.id),
              selected: address.id == selected?.id,
              onTap: () => onSelect(address),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
      AsyncError(:final error) => _TryAgain(
        error: error,
        onPressed: () => ref.invalidate(addressesProvider),
      ),
      _ => const Center(child: CircularProgressIndicator()),
    };
  }
}

class _TryAgain extends StatelessWidget {
  const _TryAgain({required this.error, required this.onPressed});

  final Object error;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          ApiProblem.from(error).offline ? t.offlineBody : t.errorBody,
          style: ThiyabiText.body,
        ),
        const SizedBox(height: 12),
        ThiyabiButton.outline(label: t.retry, onPressed: onPressed),
      ],
    );
  }
}

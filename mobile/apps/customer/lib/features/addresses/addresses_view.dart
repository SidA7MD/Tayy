import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tayy_api/session/session.dart';
import 'package:tayy_api/tayy_api.dart';
import 'package:tayy_ui/tayy_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../words.dart';
import '../start/start_views.dart';
import 'addresses_controller.dart';

(IconData, BadgeTone) addressIcon(AddressKindEnum kind) => switch (kind) {
  AddressKindEnum.home => (Icons.home_outlined, BadgeTone.amber),
  AddressKindEnum.work => (Icons.work_outline, BadgeTone.blue),
  _ => (Icons.location_on_outlined, BadgeTone.orange),
};

/// "عناويني", from the account: every saved address, each opening its form.
class AddressesView extends ConsumerWidget {
  const AddressesView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = L10n.of(context);
    return switch (ref.watch(addressesProvider)) {
      AsyncValue(value: final addresses?) => TayyScreen(
        header: TayyHeader(
          back: (
            label: t.goBack,
            onPressed: () =>
                context.canPop() ? context.pop() : context.go('/account'),
          ),
          title: t.myAddresses,
        ),
        onRefresh: () => ref.refresh(addressesProvider.future),
        bottom: TayyButton(
          label: t.addAddress,
          onPressed: () => context.push('/addresses/new'),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (addresses.isEmpty) Text(t.noAddress, style: TayyText.body),
            for (final address in addresses) ...[
              TayyRow(
                icon: addressIcon(address.kind).$1,
                tone: addressIcon(address.kind).$2,
                title: address.label,
                second: '${nameOf(t, address.zone.name)} · ${address.line}',
                trailing: address.isDefault
                    ? TayyBadge(label: t.defaultAddress, tone: BadgeTone.green)
                    : null,
                onTap: () => context.push('/addresses/${address.id}'),
              ),
              const SizedBox(height: 10),
            ],
          ],
        ),
      ),
      AsyncError(:final error) => MessageScreen(
        title: t.errorTitle,
        body: ApiProblem.from(error).offline ? t.offlineBody : t.errorBody,
        action: (
          label: t.retry,
          onPressed: () => ref.invalidate(addressesProvider),
        ),
      ),
      _ => const Scaffold(body: Center(child: CircularProgressIndicator())),
    };
  }
}

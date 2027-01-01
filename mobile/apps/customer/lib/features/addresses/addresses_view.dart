import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:thiyabi_api/session/session.dart';
import 'package:thiyabi_api/thiyabi_api.dart';
import 'package:thiyabi_ui/thiyabi_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../words.dart';
import '../start/start_views.dart';
import 'addresses_controller.dart';

(IconData, BadgeTone) addressIcon(AddressKindEnum kind) => switch (kind) {
  AddressKindEnum.home => (ThiyabiIcons.home, BadgeTone.amber),
  AddressKindEnum.work => (ThiyabiIcons.briefcase, BadgeTone.blue),
  _ => (ThiyabiIcons.mapPin, BadgeTone.orange),
};

/// "عناويني", from the account: every saved address, each opening its form.
class AddressesView extends ConsumerWidget {
  const AddressesView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = L10n.of(context);
    return switch (ref.watch(addressesProvider)) {
      AsyncValue(value: final addresses?) => ThiyabiScreen(
        header: ThiyabiHeader(
          back: (
            label: t.goBack,
            onPressed: () =>
                context.canPop() ? context.pop() : context.go('/account'),
          ),
          title: t.myAddresses,
        ),
        onRefresh: () => ref.refresh(addressesProvider.future),
        bottom: ThiyabiButton(
          label: t.addAddress,
          onPressed: () => context.push('/addresses/new'),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (addresses.isEmpty) Text(t.noAddress, style: ThiyabiText.body),
            for (final address in addresses) ...[
              ThiyabiRow(
                icon: addressIcon(address.kind).$1,
                tone: addressIcon(address.kind).$2,
                title: address.label,
                second: '${nameOf(t, address.zone.name)} · ${address.line}',
                trailing: address.isDefault
                    ? ThiyabiBadge(
                        label: t.defaultAddress,
                        tone: BadgeTone.green,
                      )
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

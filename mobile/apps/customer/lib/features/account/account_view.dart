import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:thiyabi_api/session/session.dart';
import 'package:thiyabi_api/thiyabi_api.dart';
import 'package:thiyabi_core/thiyabi_core.dart';
import 'package:thiyabi_ui/thiyabi_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../words.dart';
import 'help_row.dart';
import '../sign_in/sign_in_controller.dart';
import '../start/start_views.dart';

/// Forgotten with the screen, so the next person who signs in never sees the last one.
final customerProvider = FutureProvider.autoDispose<Customer>(
  (ref) async =>
      (await ref
              .read(sessionProvider)
              .api
              .getCustomerAccountApi()
              .getCustomer())
          .data!,
);

/// Screen 15, الحساب. Payment and notifications join it with the operations behind them.
class AccountView extends ConsumerWidget {
  const AccountView({super.key});

  Future<void> _signOut(WidgetRef ref) async {
    final signedIn = ref.read(signedInProvider.notifier);
    await ref.read(sessionProvider).end();
    signedIn.set(false);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = L10n.of(context);
    return switch (ref.watch(customerProvider)) {
      AsyncValue(value: final me?) => ThiyabiScreen(
        header: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: ThiyabiColors.amber, width: 1.5),
              ),
              child: Text(
                me.fullName.characters.first,
                style: thiyabiText(
                  20,
                  FontWeight.w600,
                  color: ThiyabiColors.amber,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: ThiyabiHeader(
                title: me.fullName,
                subtitle: formatPhone(me.phone),
              ),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ThiyabiRow(
              icon: ThiyabiIcons.mapPin,
              tone: BadgeTone.orange,
              title: t.district,
              second: nameOf(t, me.zone.name),
            ),
            const SizedBox(height: 10),
            ThiyabiRow(
              icon: ThiyabiIcons.home,
              tone: BadgeTone.amber,
              title: t.myAddresses,
              trailing: const Icon(
                ThiyabiIcons.chevronRight,
                size: 18,
                color: ThiyabiColors.muted,
              ),
              onTap: () => context.push('/addresses'),
            ),
            const SizedBox(height: 10),
            ThiyabiRow(
              icon: ThiyabiIcons.globe,
              tone: BadgeTone.blue,
              title: t.language,
              trailing: Text(t.otherLanguage, style: ThiyabiText.name),
              onTap: ref.read(localeProvider.notifier).toggle,
            ),
            const SizedBox(height: 10),
            const HelpRow(),
            const SizedBox(height: 32),
            ThiyabiButton.outline(
              label: t.signOut,
              icon: ThiyabiIcons.signOut,
              onPressed: () => _signOut(ref),
            ),
          ],
        ),
      ),
      AsyncError(:final error) => MessageScreen(
        title: t.errorTitle,
        body: ApiProblem.from(error).offline ? t.offlineBody : t.errorBody,
        action: (
          label: t.retry,
          onPressed: () => ref.invalidate(customerProvider),
        ),
      ),
      _ => const Scaffold(body: Center(child: CircularProgressIndicator())),
    };
  }
}

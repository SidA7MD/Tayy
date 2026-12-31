import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tayy_api/session/session.dart';
import 'package:tayy_api/tayy_api.dart';
import 'package:tayy_core/tayy_core.dart';
import 'package:tayy_ui/tayy_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../sign_in/sign_in_controller.dart';
import '../start/start_views.dart';

final customerProvider = FutureProvider<Customer>(
  (ref) async =>
      (await ref
              .read(sessionProvider)
              .api
              .getCustomerAccountApi()
              .getCustomer())
          .data!,
);

/// Screen 15, الحساب, reduced to what phase 1 needs: who is signed in, and signing out.
class AccountView extends ConsumerWidget {
  const AccountView({super.key});

  Future<void> _signOut(WidgetRef ref) async {
    await ref.read(sessionProvider).end();
    ref.read(signedInProvider.notifier).set(false);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = L10n.of(context);
    final language = ref.watch(localeProvider).languageCode;
    return switch (ref.watch(customerProvider)) {
      AsyncData(value: final me) => Scaffold(
        appBar: AppBar(
          backgroundColor: TayyColors.page,
          elevation: 0,
          actions: [
            TextButton(
              onPressed: ref.read(localeProvider.notifier).toggle,
              child: Text(t.otherLanguage, style: TayyText.name),
            ),
          ],
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsetsDirectional.all(24),
            children: [
              Text(t.hello(me.fullName), style: TayyText.title),
              const SizedBox(height: 16),
              TayyCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(formatPhone(me.phone), style: TayyText.name),
                    const SizedBox(height: 4),
                    Text(
                      language == 'ar' ? me.zone.name.ar : me.zone.name.fr,
                      style: TayyText.second,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              TayyButton.outline(
                label: t.signOut,
                onPressed: () => _signOut(ref),
              ),
            ],
          ),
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

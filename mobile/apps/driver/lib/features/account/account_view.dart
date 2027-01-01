import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tayy_core/tayy_core.dart';
import 'package:tayy_ui/tayy_ui.dart';

import '../../config.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../day/day_controller.dart';
import '../sign_in/sign_in_controller.dart';

/// Language and sign out. What the server does not have yet keeps the driver signed in.
class AccountView extends ConsumerWidget {
  const AccountView({super.key});

  Future<void> _signOut(WidgetRef ref) async {
    final access = ref.read(accessProvider.notifier);
    final day = ref.read(dayProvider.notifier);
    await ref.read(sessionProvider).end();
    await day.reset();
    access.set(Access.signedOut);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = L10n.of(context);
    final state = ref.watch(dayProvider);
    return TayyScreen(
      header: TayyHeader(
        title: state.day?.name ?? '',
        subtitle: formatPhone(state.day?.phone ?? ''),
        back: (label: t.round, onPressed: () => context.pop()),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TayyRow(
            icon: Icons.language,
            tone: BadgeTone.blue,
            title: t.language,
            trailing: Text(t.otherLanguage, style: TayyText.name),
            onTap: ref.read(localeProvider.notifier).toggle,
          ),
          if (state.day?.dispatchPhone case final phone?) ...[
            const SizedBox(height: 10),
            TayyRow(
              icon: Icons.support_agent,
              tone: BadgeTone.amber,
              title: t.dispatch,
              second: formatPhone(phone),
            ),
          ],
          const SizedBox(height: 32),
          if (state.unsent > 0) ...[
            Text(t.signOutLater(state.unsent), style: TayyText.second),
            const SizedBox(height: 8),
          ],
          TayyButton.outline(
            label: t.signOut,
            large: true,
            onPressed: state.unsent > 0 ? null : () => _signOut(ref),
          ),
          const SizedBox(height: 24),
          Center(
            child: Text(t.version(isolate(appVersion)), style: TayyText.second),
          ),
        ],
      ),
    );
  }
}

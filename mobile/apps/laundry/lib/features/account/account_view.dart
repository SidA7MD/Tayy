import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tayy_core/tayy_core.dart';
import 'package:tayy_ui/tayy_ui.dart';

import '../../config.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../words.dart';
import '../jobs/jobs_controller.dart';
import '../jobs/jobs_view.dart';
import '../sign_in/sign_in_controller.dart';

/// The laundry: its load, whether it takes new orders, the language, and sign out.
class AccountView extends ConsumerStatefulWidget {
  const AccountView({super.key});

  @override
  ConsumerState<AccountView> createState() => _AccountViewState();
}

class _AccountViewState extends ConsumerState<AccountView> {
  bool _busy = false;

  Future<void> _accept(bool accepting) async {
    final t = L10n.of(context);
    setState(() => _busy = true);
    final code = await ref
        .read(jobsProvider.notifier)
        .setAvailability(accepting);
    if (!mounted) return;
    setState(() => _busy = false);
    // Paused by the team, the switch does not move: say why.
    final stuck =
        code == null && ref.read(jobsProvider).me?.acceptingJobs != accepting;
    if (code == null && !stuck) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(stuck ? t.pausedByTayy : refusal(t, code!))),
      );
  }

  Future<void> _signOut() async {
    final access = ref.read(accessProvider.notifier);
    final jobs = ref.read(jobsProvider.notifier);
    await ref.read(sessionProvider).end();
    await jobs.reset();
    access.set(Access.signedOut);
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final me = ref.watch(jobsProvider.select((s) => s.me));
    final language = ref.watch(localeProvider).languageCode;
    return TayyScreen(
      header: TayyHeader(
        title: me == null ? t.tabLaundry : t.laundryNamed(nameOf(t, me.name)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (me != null) ...[
            TayyRow(
              icon: TayyIcons.laundry,
              tone: me.loadToday > me.dailyCapacity
                  ? BadgeTone.red
                  : BadgeTone.blue,
              title: t.load,
              second: t.loadOf(
                isolate(
                  '${formatNumber(me.loadToday)} / ${formatNumber(me.dailyCapacity)}',
                ),
              ),
            ),
            const SizedBox(height: 18),
            TayyLabel(t.newOrders),
            TayySegments(
              value: me.acceptingJobs,
              options: [(true, t.accept), (false, t.pause)],
              onChanged: (accepting) {
                if (!_busy && accepting != me.acceptingJobs) _accept(accepting);
              },
            ),
            const SizedBox(height: 6),
            Text(t.pauseHint, style: TayyText.second),
            const SizedBox(height: 18),
          ],
          TayyLabel(t.language),
          TayySegments(
            value: language,
            options: const [('ar', 'العربية'), ('fr', 'Français')],
            onChanged: (code) {
              if (language != code) ref.read(localeProvider.notifier).toggle();
            },
          ),
          const SizedBox(height: 28),
          const CallTayy(),
          const SizedBox(height: 10),
          TayyButton.outline(
            label: t.signOut,
            icon: TayyIcons.signOut,
            onPressed: _signOut,
          ),
          const SizedBox(height: 20),
          Center(
            child: Text(t.version(isolate(appVersion)), style: TayyText.second),
          ),
        ],
      ),
    );
  }
}

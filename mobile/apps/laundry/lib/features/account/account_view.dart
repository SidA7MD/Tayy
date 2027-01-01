import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thiyabi_core/thiyabi_core.dart';
import 'package:thiyabi_ui/thiyabi_ui.dart';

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
        SnackBar(content: Text(stuck ? t.pausedByThiyabi : refusal(t, code!))),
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
    return ThiyabiScreen(
      header: ThiyabiHeader(
        title: me == null ? t.tabLaundry : t.laundryNamed(nameOf(t, me.name)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (me != null) ...[
            ThiyabiRow(
              icon: ThiyabiIcons.laundry,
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
            ThiyabiLabel(t.newOrders),
            ThiyabiSegments(
              value: me.acceptingJobs,
              options: [(true, t.accept), (false, t.pause)],
              onChanged: (accepting) {
                if (!_busy && accepting != me.acceptingJobs) _accept(accepting);
              },
            ),
            const SizedBox(height: 6),
            Text(t.pauseHint, style: ThiyabiText.second),
            const SizedBox(height: 18),
          ],
          ThiyabiLabel(t.language),
          ThiyabiSegments(
            value: language,
            options: const [('ar', 'العربية'), ('fr', 'Français')],
            onChanged: (code) {
              if (language != code) ref.read(localeProvider.notifier).toggle();
            },
          ),
          const SizedBox(height: 28),
          const CallThiyabi(),
          const SizedBox(height: 10),
          ThiyabiButton.outline(
            label: t.signOut,
            icon: ThiyabiIcons.signOut,
            onPressed: _signOut,
          ),
          const SizedBox(height: 20),
          Center(
            child: Text(
              t.version(isolate(appVersion)),
              style: ThiyabiText.second,
            ),
          ),
        ],
      ),
    );
  }
}

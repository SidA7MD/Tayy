import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tayy_core/tayy_core.dart';
import 'package:tayy_ui/tayy_ui.dart';

import '../../calls.dart';
import '../../config.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../words.dart';
import '../day/day_controller.dart';
import '../sign_in/sign_in_controller.dart';

/// Who he is, the language, the cash he holds, and sign out. What the server does not have yet keeps the driver signed in.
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
    final day = state.day;
    final language = ref.watch(localeProvider).languageCode;
    return TayyScreen(
      header: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: TayyColors.amber,
            child: Text(
              (day?.name ?? ' ').characters.first,
              style: tayyText(22, FontWeight.w700),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: TayyHeader(
              title: day?.name ?? '',
              subtitle: formatPhone(day?.phone ?? ''),
            ),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(t.language, style: TayyText.name),
          const SizedBox(height: 8),
          Row(
            children: [
              for (final (i, (code, name)) in const [
                ('ar', 'العربية'),
                ('fr', 'Français'),
              ].indexed) ...[
                if (i > 0) const SizedBox(width: 10),
                Expanded(
                  child: TayyToggle(
                    label: name,
                    on: language == code,
                    onChanged: (_) {
                      if (language != code) {
                        ref.read(localeProvider.notifier).toggle();
                      }
                    },
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 20),
          if (day != null) ...[
            TayyRow(
              icon: Icons.toggle_on_outlined,
              tone: day.onDuty ? BadgeTone.green : BadgeTone.orange,
              title: t.duty,
              second: day.onDuty ? t.onDuty : t.offDuty,
            ),
            const SizedBox(height: 10),
            TayyRow(
              icon: Icons.payments_outlined,
              tone: BadgeTone.amber,
              title: t.cashHeld,
              second: day.cashLimit == null
                  ? formatMoney(day.cash, localeOf(t))
                  : t.cashOf(
                      formatNumber(day.cash),
                      formatMoney(day.cashLimit!, localeOf(t)),
                    ),
            ),
            if (day.vehicle case final vehicle?) ...[
              const SizedBox(height: 10),
              TayyRow(
                icon: Icons.two_wheeler,
                tone: BadgeTone.blue,
                title: t.vehicle,
                second: vehicle,
              ),
            ],
          ],
          if (day?.dispatchPhone case final phone?) ...[
            const SizedBox(height: 10),
            TayyRow(
              icon: Icons.support_agent,
              tone: BadgeTone.green,
              title: t.callDispatch,
              second: formatPhone(phone),
              onTap: () => ref.read(callProvider)(phone),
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

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:thiyabi_core/thiyabi_core.dart';
import 'package:thiyabi_ui/thiyabi_ui.dart';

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
    return ThiyabiScreen(
      header: Row(
        children: [
          CircleAvatar(
            radius: 25,
            backgroundColor: ThiyabiColors.amber,
            child: Text(
              (day?.name ?? ' ').characters.first,
              style: thiyabiText(20, FontWeight.w700),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: ThiyabiHeader(
              title: day?.name ?? '',
              subtitle: formatPhone(day?.phone ?? ''),
            ),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ThiyabiLabel(t.language),
          ThiyabiSegments(
            value: language,
            options: const [('ar', 'العربية'), ('fr', 'Français')],
            onChanged: (code) {
              if (language != code) ref.read(localeProvider.notifier).toggle();
            },
          ),
          const SizedBox(height: 20),
          ThiyabiRow(
            icon: ThiyabiIcons.orders,
            tone: BadgeTone.blue,
            title: t.myDays,
            second: t.myDaysHint,
            trailing: const Icon(ThiyabiIcons.chevronRight, size: 18),
            onTap: () => context.push('/days'),
          ),
          const SizedBox(height: 10),
          if (day != null) ...[
            ThiyabiRow(
              icon: ThiyabiIcons.power,
              tone: day.onDuty ? BadgeTone.green : BadgeTone.orange,
              title: t.duty,
              second: day.onDuty ? t.onDuty : t.offDuty,
            ),
            const SizedBox(height: 10),
            ThiyabiRow(
              icon: ThiyabiIcons.cash,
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
              ThiyabiRow(
                icon: ThiyabiIcons.motorbike,
                tone: BadgeTone.blue,
                title: t.vehicle,
                second: vehicle,
              ),
            ],
          ],
          if (day?.dispatchPhone case final phone?) ...[
            const SizedBox(height: 10),
            ThiyabiRow(
              icon: ThiyabiIcons.support,
              tone: BadgeTone.green,
              title: t.callDispatch,
              second: formatPhone(phone),
              onTap: () => ref.read(callProvider)(phone),
            ),
          ],
          const SizedBox(height: 32),
          if (state.unsent > 0) ...[
            Text(t.signOutLater(state.unsent), style: ThiyabiText.second),
            const SizedBox(height: 8),
          ],
          ThiyabiButton.outline(
            label: t.signOut,
            icon: ThiyabiIcons.signOut,
            onPressed: state.unsent > 0 ? null : () => _signOut(ref),
          ),
          const SizedBox(height: 24),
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

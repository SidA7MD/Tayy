import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tayy_ui/tayy_ui.dart';

import '../../calls.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../words.dart';
import '../day/day.dart';
import '../day/day_controller.dart';

/// The whole job in five pictures, and someone to call.
class HelpView extends ConsumerWidget {
  const HelpView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = L10n.of(context);
    final phone = ref.watch(dayProvider).day?.dispatchPhone;
    final steps = [
      (Icons.toggle_on_outlined, BadgeTone.green, t.help1, t.help1Body),
      (iconOf(StopKind.pickup), BadgeTone.amber, t.help2, t.help2Body),
      (iconOf(StopKind.dropoff), BadgeTone.blue, t.help3, t.help3Body),
      (iconOf(StopKind.collect), BadgeTone.blue, t.help4, t.help4Body),
      (iconOf(StopKind.delivery), BadgeTone.green, t.help5, t.help5Body),
    ];
    return TayyScreen(
      header: Row(
        children: [
          Expanded(child: TayyHeader(title: t.helpTitle)),
          TextButton(
            onPressed: ref.read(localeProvider.notifier).toggle,
            child: Text(
              t.otherLanguage,
              style: tayyText(15, FontWeight.w600, color: TayyColors.amber),
            ),
          ),
        ],
      ),
      bottom: phone == null
          ? null
          : TayyButton(
              label: t.callDispatch,
              large: true,
              onPressed: () => ref.read(callProvider)(phone),
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, (icon, tone, title, body)) in steps.indexed) ...[
            TayyRow(
              icon: icon,
              tone: tone,
              title: '${i + 1}. $title',
              second: body,
            ),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 8),
          TayyPromise(title: t.offlineTitle, line: t.helpOffline),
        ],
      ),
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thiyabi_core/thiyabi_core.dart';
import 'package:thiyabi_ui/thiyabi_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/app_localizations.dart';
import '../start/start_check.dart';

/// Opens a WhatsApp conversation with the support. Replaced in tests.
final chatProvider = Provider<Future<void> Function(String phone, String text)>(
  (ref) =>
      (phone, text) => launchUrl(
        Uri.https('wa.me', '/${phone.replaceAll(RegExp(r'\D'), '')}', {
          if (text.isNotEmpty) 'text': text,
        }),
        mode: LaunchMode.externalApplication,
      ),
);

/// A person to write to, one tap away. From an order, its number is already in the message.
class HelpRow extends ConsumerWidget {
  const HelpRow({super.key, this.code});

  final String? code;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = L10n.of(context);
    return switch (ref.watch(startCheckProvider).value) {
      Ready(:final config) => ThiyabiRow(
        icon: ThiyabiIcons.support,
        tone: BadgeTone.green,
        title: t.help,
        second: t.helpHint(isolate(config.supportHours)),
        trailing: const Icon(
          ThiyabiIcons.chevronRight,
          size: 18,
          color: ThiyabiColors.muted,
        ),
        onTap: () => ref.read(chatProvider)(
          config.supportWhatsApp,
          code == null ? '' : t.helpAbout(code!),
        ),
      ),
      _ => const SizedBox.shrink(),
    };
  }
}

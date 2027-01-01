import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tayy_api/tayy_api.dart';
import 'package:tayy_core/tayy_core.dart';
import 'package:tayy_ui/tayy_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../config.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';

/// Maintenance and the oldest version allowed. Without an answer the app opens: a driver works without network.
final startConfigProvider = FutureProvider<PublicConfig>(
  (ref) async =>
      (await ref.read(sessionProvider).api.getPublicApi().getPublicConfig())
          .data!,
  retry: (_, _) => null,
);

class StartGate extends ConsumerWidget {
  const StartGate({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = L10n.of(context);
    final config = ref.watch(startConfigProvider).value;
    if (config == null) return child;
    if (isOlderThan(
      appVersion,
      minimumFor(config.minVersion, app: 'driver', platform: 'android'),
    )) {
      return MessageScreen(
        title: t.updateTitle,
        body: t.updateBody,
        label: t.updateButton,
        onPressed: () => launchUrl(
          Uri.parse(storeUrl),
          mode: LaunchMode.externalApplication,
        ),
      );
    }
    if (config.maintenance) {
      final message = config.maintenanceMessage;
      return MessageScreen(
        title: t.maintenanceTitle,
        body:
            (t.localeName == 'fr' ? message?.fr : message?.ar) ??
            t.maintenanceBody,
        label: t.retry,
        onPressed: () => ref.invalidate(startConfigProvider),
      );
    }
    return child;
  }
}

/// One message and one thing to do.
class MessageScreen extends StatelessWidget {
  const MessageScreen({
    super.key,
    required this.title,
    required this.body,
    required this.label,
    required this.onPressed,
  });

  final String title;
  final String body;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Spacer(),
            Text(title, style: TayyText.title, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            Text(body, style: TayyText.body, textAlign: TextAlign.center),
            const Spacer(),
            TayyButton(label: label, large: true, onPressed: onPressed),
          ],
        ),
      ),
    ),
  );
}

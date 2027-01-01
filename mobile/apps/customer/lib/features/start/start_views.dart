import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thiyabi_ui/thiyabi_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../config.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import 'start_check.dart';

/// Stands in front of every screen until the start check says the app may be used.
class StartGate extends ConsumerWidget {
  const StartGate({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = L10n.of(context);
    final language = ref.watch(localeProvider).languageCode;
    void retry() => ref.read(startCheckProvider.notifier).retry();

    return switch (ref.watch(startCheckProvider)) {
      AsyncData(value: Ready()) => child,
      AsyncData(value: UnderMaintenance(:final message)) => MessageScreen(
        title: t.maintenanceTitle,
        body:
            (language == 'ar' ? message?.ar : message?.fr) ?? t.maintenanceBody,
        action: (label: t.retry, onPressed: retry),
      ),
      AsyncData(value: UpdateRequired()) => MessageScreen(
        title: t.updateTitle,
        body: t.updateBody,
        action: (
          label: t.updateButton,
          onPressed: () => launchUrl(
            Uri.parse(storeUrl),
            mode: LaunchMode.externalApplication,
          ),
        ),
      ),
      AsyncData(value: Offline()) => MessageScreen(
        title: t.offlineTitle,
        body: t.offlineBody,
        action: (label: t.retry, onPressed: retry),
      ),
      AsyncData(value: Failed(:final problem)) => MessageScreen(
        title: t.errorTitle,
        body: t.errorBody,
        note: problem.traceId == null
            ? null
            : t.errorReference(problem.traceId!),
        action: (label: t.retry, onPressed: retry),
      ),
      _ => const _Splash(),
    };
  }
}

class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) => const Scaffold(
    backgroundColor: ThiyabiColors.navy,
    body: Center(child: ThiyabiMark(size: 112)),
  );
}

/// One message, one action, and the language button: maintenance, update, offline, error.
class MessageScreen extends ConsumerWidget {
  const MessageScreen({
    super.key,
    required this.title,
    required this.body,
    this.note,
    this.action,
  });

  final String title;
  final String body;
  final String? note;
  final ({String label, VoidCallback onPressed})? action;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ThiyabiMessage(
    title: title,
    body: body,
    note: note,
    language: ThiyabiLanguagePill(
      label: L10n.of(context).otherLanguage,
      onNavy: false,
      onPressed: ref.read(localeProvider.notifier).toggle,
    ),
    action: action,
  );
}

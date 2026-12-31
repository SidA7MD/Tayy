import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tayy_ui/tayy_ui.dart';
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
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: TayyColors.navy,
    body: Center(
      child: Text(
        'طيّ',
        style: tayyText(40, FontWeight.w700, color: TayyColors.amber),
      ),
    ),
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
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsetsDirectional.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  onPressed: ref.read(localeProvider.notifier).toggle,
                  child: Text(
                    L10n.of(context).otherLanguage,
                    style: TayyText.name,
                  ),
                ),
              ),
              const Spacer(),
              Text(title, style: TayyText.title, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              Text(body, style: TayyText.body, textAlign: TextAlign.center),
              if (note != null) ...[
                const SizedBox(height: 8),
                Text(
                  note!,
                  style: TayyText.second,
                  textAlign: TextAlign.center,
                ),
              ],
              const Spacer(),
              if (action case final a?)
                TayyButton(label: a.label, onPressed: a.onPressed),
            ],
          ),
        ),
      ),
    );
  }
}

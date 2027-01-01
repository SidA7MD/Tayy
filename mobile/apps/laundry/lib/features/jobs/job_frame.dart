import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:thiyabi_api/thiyabi_api.dart';
import 'package:thiyabi_ui/thiyabi_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../words.dart';
import '../start/start_gate.dart';
import 'jobs_controller.dart';

/// The frame of a job that is open: the way back, its code, and when it must be ready.
class JobFrame extends ConsumerWidget {
  const JobFrame({
    super.key,
    required this.orderId,
    required this.title,
    required this.allows,
    required this.content,
    required this.bottom,
  });

  final String orderId;
  final String title;

  /// Whether this screen still makes sense for the job: another person may have been faster.
  final bool Function(LaundryJob job) allows;
  final Widget Function(LaundryJob job) content;
  final List<Widget> Function(LaundryJob job) bottom;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = L10n.of(context);
    final job = ref.watch(jobsProvider.select((s) => s.find(orderId)));
    if (job == null || !allows(job)) {
      return MessageScreen(
        title: t.jobClosedTitle,
        body: t.jobClosedBody,
        label: t.backToJobs,
        onPressed: () => context.go('/'),
      );
    }
    return ThiyabiScreen(
      header: ThiyabiStepHeader(
        title: title,
        subtitle: dueOf(t, job.dueAt, ref.read(clockProvider)()),
        step: '\u2066${job.code}\u2069',
        back: (label: t.tabJobs, onPressed: () => leaveJob(context)),
      ),
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (i, button) in bottom(job).indexed) ...[
            if (i > 0) const SizedBox(height: 10),
            button,
          ],
        ],
      ),
      child: content(job),
    );
  }
}

void leaveJob(BuildContext context) =>
    context.canPop() ? context.pop() : context.go('/');

/// The last refusal, in plain words.
class RefusalText extends StatelessWidget {
  const RefusalText(this.code, {super.key});

  final String? code;

  @override
  Widget build(BuildContext context) => code == null
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsetsDirectional.only(top: 12),
          child: Semantics(
            liveRegion: true,
            child: Text(
              refusal(L10n.of(context), code!),
              style: thiyabiText(
                14,
                FontWeight.w600,
                color: ThiyabiColors.error,
              ),
            ),
          ),
        );
}

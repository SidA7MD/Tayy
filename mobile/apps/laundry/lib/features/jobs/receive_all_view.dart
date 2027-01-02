import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thiyabi_api/thiyabi_api.dart';
import 'package:thiyabi_core/thiyabi_core.dart';
import 'package:thiyabi_ui/thiyabi_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../words.dart';
import 'job_frame.dart';
import 'jobs_controller.dart';

/// The driver brings every order of the evening at once: one page to tick all the bags while he is still there.
class ReceiveAllView extends ConsumerStatefulWidget {
  const ReceiveAllView({super.key});

  @override
  ConsumerState<ReceiveAllView> createState() => _ReceiveAllViewState();
}

class _ReceiveAllViewState extends ConsumerState<ReceiveAllView> {
  final _ticked = <String>{};
  bool _busy = false;
  String? _refused;

  Future<void> _confirm(List<LaundryJob> full) async {
    setState(() {
      _busy = true;
      _refused = null;
    });
    for (final job in full) {
      final code = await ref
          .read(jobsProvider.notifier)
          .receive(job.orderId, job.bagLetters);
      if (!mounted) return;
      // What is confirmed has left the page; the others can be tried again.
      if (code != null) {
        setState(() {
          _busy = false;
          _refused = code;
        });
        return;
      }
    }
    leaveJob(context);
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final jobs = [
      for (final job in ref.watch(jobsProvider).jobs ?? <LaundryJob>[])
        if (job.state == LaundryJobStateEnum.incoming &&
            job.bagLetters.isNotEmpty &&
            !job.onHold)
          job,
    ];
    String key(LaundryJob job, String letter) => '${job.orderId}$letter';
    int count(LaundryJob job) =>
        job.bagLetters.where((l) => _ticked.contains(key(job, l))).length;
    final full = [
      for (final job in jobs)
        if (count(job) == job.bagLetters.length) job,
    ];
    final half = jobs.any((j) => count(j) > 0 && !full.contains(j));
    return ThiyabiScreen(
      header: ThiyabiHeader(
        title: t.receiveTitle,
        subtitle: t.orderCount(jobs.length),
        back: (label: t.tabJobs, onPressed: () => leaveJob(context)),
      ),
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (half || full.isEmpty) ...[
            Text(
              t.tickOrders,
              style: ThiyabiText.second,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
          ],
          ThiyabiButton(
            label: t.receive,
            onPressed: _busy || half || full.isEmpty
                ? null
                : () => _confirm(full),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(t.receiveBody, style: ThiyabiText.body),
          const SizedBox(height: 14),
          for (final job in jobs) ...[
            ThiyabiCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(isolate(job.code), style: ThiyabiText.name),
                  const SizedBox(height: 10),
                  for (final letter in job.bagLetters) ...[
                    ThiyabiToggle(
                      label: sealOf(job, letter),
                      on: _ticked.contains(key(job, letter)),
                      onChanged: (on) => setState(
                        () => on
                            ? _ticked.add(key(job, letter))
                            : _ticked.remove(key(job, letter)),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          RefusalText(_refused),
        ],
      ),
    );
  }
}

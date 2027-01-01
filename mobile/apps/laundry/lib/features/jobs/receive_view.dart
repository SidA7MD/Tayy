import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:thiyabi_api/thiyabi_api.dart';
import 'package:thiyabi_ui/thiyabi_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../words.dart';
import 'job_frame.dart';
import 'jobs_controller.dart';

/// Each bag is ticked with its seal, so that one that is missing is noticed while the driver is still there.
class ReceiveView extends ConsumerStatefulWidget {
  const ReceiveView({super.key, required this.orderId});

  final String orderId;

  @override
  ConsumerState<ReceiveView> createState() => _ReceiveViewState();
}

class _ReceiveViewState extends ConsumerState<ReceiveView> {
  final _ticked = <String>{};
  bool _busy = false;
  String? _refused;

  Future<void> _confirm(LaundryJob job) async {
    setState(() {
      _busy = true;
      _refused = null;
    });
    final code = await ref
        .read(jobsProvider.notifier)
        .receive(job.orderId, job.bagLetters);
    if (!mounted) return;
    if (code == null) return leaveJob(context);
    setState(() {
      _busy = false;
      _refused = code;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    bool all(LaundryJob job) => job.bagLetters.every(_ticked.contains);
    return JobFrame(
      orderId: widget.orderId,
      title: t.receiveTitle,
      // While it is being sent the job moves on: the screen closes by itself, not with a message.
      allows: (job) =>
          _busy ||
          (job.state == LaundryJobStateEnum.incoming &&
              job.bagLetters.isNotEmpty &&
              !job.onHold),
      content: (job) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(t.receiveBody, style: ThiyabiText.body),
          const SizedBox(height: 14),
          for (final letter in job.bagLetters) ...[
            ThiyabiToggle(
              label: sealOf(job, letter),
              on: _ticked.contains(letter),
              onChanged: (on) => setState(
                () => on ? _ticked.add(letter) : _ticked.remove(letter),
              ),
            ),
            const SizedBox(height: 10),
          ],
          RefusalText(_refused),
        ],
      ),
      bottom: (job) => [
        ThiyabiButton.outline(
          label: t.problemCall,
          onPressed: _busy
              ? null
              : () => context.push('/jobs/${job.orderId}/issue'),
        ),
        if (!all(job))
          Text(
            t.tickAll,
            style: ThiyabiText.second,
            textAlign: TextAlign.center,
          ),
        ThiyabiButton(
          label: t.receive,
          onPressed: _busy || !all(job) ? null : () => _confirm(job),
        ),
      ],
    );
  }
}

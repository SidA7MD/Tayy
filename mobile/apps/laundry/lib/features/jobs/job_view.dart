import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:thiyabi_api/thiyabi_api.dart';
import 'package:thiyabi_core/thiyabi_core.dart';
import 'package:thiyabi_ui/thiyabi_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../words.dart';
import '../money/money_controller.dart';
import 'job_frame.dart';
import 'jobs_controller.dart';
import 'jobs_view.dart';

/// Everything about one job: where it is, its bags, its pieces, what it earns, and the next thing to do.
class JobView extends ConsumerStatefulWidget {
  const JobView({super.key, required this.orderId});

  final String orderId;

  @override
  ConsumerState<JobView> createState() => _JobViewState();
}

class _JobViewState extends ConsumerState<JobView> {
  bool _busy = false;
  String? _refused;

  Future<void> _ready(LaundryJob job) async {
    if (!await sureItIsReady(context, job) || !mounted) return;
    setState(() {
      _busy = true;
      _refused = null;
    });
    final code = await ref.read(jobsProvider.notifier).ready(job.orderId);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _refused = code;
    });
    if (code == null) ref.invalidate(moneyProvider);
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    void open(String page) => context.push('/jobs/${widget.orderId}/$page');
    return JobFrame(
      orderId: widget.orderId,
      title: t.pageOfJob,
      allows: (_) => true,
      content: (job) {
        final (label, tone) = badgeOf(t, job);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ThiyabiCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      ThiyabiBadge(label: label, tone: tone),
                      if (job.separateWhites)
                        ThiyabiBadge(
                          label: t.separateWhites,
                          tone: BadgeTone.blue,
                        ),
                      if (job.lightStarch)
                        ThiyabiBadge(
                          label: t.lightStarch,
                          tone: BadgeTone.blue,
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(_step(t, job), style: ThiyabiText.body),
                  if (job.bagLetters.isNotEmpty) ...[
                    const Divider(height: 26, color: ThiyabiColors.line),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            t.bagCount(job.bagLetters.length),
                            style: thiyabiText(15, FontWeight.w600),
                          ),
                        ),
                        Text(
                          isolate(job.bagLetters.join(' · ')),
                          style: thiyabiText(15, FontWeight.w600),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            if (job.state == LaundryJobStateEnum.ready && !job.onHold)
              if (job.collectionCode case final code?) ...[
                const SizedBox(height: 12),
                JobCode(code: code),
              ],
            const SizedBox(height: 12),
            if (job.amount case final amount?) ...[
              ThiyabiAmount(
                label: t.jobAmount,
                amount: formatMoney(amount, localeOf(t)),
                line: t.pieceCount(job.pieces ?? 0),
              ),
              const SizedBox(height: 12),
            ] else
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  start: 2,
                  top: 8,
                  bottom: 8,
                ),
                child: Text(
                  t.pricePerPiece,
                  style: thiyabiText(14, FontWeight.w600),
                ),
              ),
            JobPieces(job: job),
            if (job.countEditableUntil case final until?
                when !job.onHold && until.isAfter(ref.read(clockProvider)()))
              TextButton(
                onPressed: () => open('count'),
                child: Text(
                  t.fixCountUntil(hourAndMinutes(t, until)),
                  style: thiyabiText(13, FontWeight.w600),
                ),
              ),
            RefusalText(_refused),
          ],
        );
      },
      bottom: (job) => [
        if (job.onHold ||
            job.state == LaundryJobStateEnum.ready ||
            job.state == LaundryJobStateEnum.incoming)
          const CallThiyabi()
        else if (job.state == LaundryJobStateEnum.toCount ||
            job.state == LaundryJobStateEnum.washing)
          ThiyabiButton.outline(
            label: t.problemCall,
            onPressed: _busy ? null : () => open('issue'),
          ),
        if (!job.onHold)
          switch (job.state) {
            LaundryJobStateEnum.incoming when job.bagLetters.isNotEmpty =>
              ThiyabiButton(label: t.receive, onPressed: () => open('receive')),
            LaundryJobStateEnum.toCount => ThiyabiButton(
              label: t.countTitle,
              onPressed: () => open('count'),
            ),
            LaundryJobStateEnum.washing => ThiyabiButton(
              label: t.washingDone,
              onPressed: _busy ? null : () => _ready(job),
            ),
            _ => const SizedBox.shrink(),
          },
      ],
    );
  }

  static String _step(L10n t, LaundryJob job) => job.onHold
      ? t.holdBody
      : switch (job.state) {
          LaundryJobStateEnum.incoming =>
            job.bagLetters.isEmpty ? t.step_coming : t.step_receive,
          LaundryJobStateEnum.toCount => t.step_count,
          LaundryJobStateEnum.washing => t.step_wash,
          _ => t.step_ready,
        };
}

/// What was counted, line by line, or the price of each kind before the count.
class JobPieces extends StatelessWidget {
  const JobPieces({super.key, required this.job});

  final LaundryJob job;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final counted = job.pieces != null;
    final lines = job.categories.where(
      (c) => !counted || (c.quantity ?? 0) > 0,
    );
    return ThiyabiCard(
      child: Column(
        children: [
          for (final (i, line) in lines.indexed) ...[
            if (i > 0) const Divider(height: 22, color: ThiyabiColors.line),
            Row(
              children: [
                Expanded(
                  child: Text(nameOf(t, line.name), style: ThiyabiText.body),
                ),
                Text(
                  counted
                      ? isolate(
                          '${formatNumber(line.quantity!)} × ${formatNumber(line.price)}',
                        )
                      : formatMoney(line.price, localeOf(t)),
                  style: thiyabiText(15, FontWeight.w600),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

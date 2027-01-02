import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:thiyabi_api/thiyabi_api.dart';
import 'package:thiyabi_core/thiyabi_core.dart';
import 'package:thiyabi_ui/thiyabi_ui.dart';

import '../../calls.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../words.dart';
import '../money/money_controller.dart';
import '../start/start_gate.dart';
import 'jobs_controller.dart';

/// Screen 2, أعمال من ثيابي: what to do now first, then what waits for the driver, then what is on its way.
class JobsView extends ConsumerStatefulWidget {
  const JobsView({super.key});

  @override
  ConsumerState<JobsView> createState() => _JobsViewState();
}

class _JobsViewState extends ConsumerState<JobsView> {
  late final Timer _timer;
  late final AppLifecycleListener _life;

  @override
  void initState() {
    super.initState();
    void refresh() {
      ref.read(jobsProvider.notifier).refresh().ignore();
      // The money was not there yet, without network for example.
      if (ref.read(moneyProvider).hasError) ref.invalidate(moneyProvider);
    }

    Future.microtask(refresh);
    _timer = Timer.periodic(const Duration(seconds: 30), (_) => refresh());
    _life = AppLifecycleListener(onResume: refresh);
  }

  @override
  void dispose() {
    _timer.cancel();
    _life.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    ref.listen(jobsProvider.select((s) => s.jobs), (before, after) {
      if (before == null || after == null) return;
      final old = {for (final job in before) job.orderId: job};
      final more = after.where((job) => !old.containsKey(job.orderId)).length;
      final coming = after
          .where(
            (job) =>
                job.state == LaundryJobStateEnum.incoming &&
                job.bagLetters.isNotEmpty &&
                (old[job.orderId]?.bagLetters.isEmpty ?? false),
          )
          .firstOrNull;
      if (coming != null) {
        thiyabiNotice(context, t.bagsOnTheWay(isolate(coming.code)));
      } else if (more > 0) {
        thiyabiNotice(context, t.newJobs(more));
      }
    });
    final state = ref.watch(jobsProvider);
    final now = ref.read(clockProvider)();
    void refresh() => ref.read(jobsProvider.notifier).refresh().ignore();
    final jobs = state.jobs;
    if (jobs == null) {
      return state.problem == null
          ? const Scaffold(body: Center(child: CircularProgressIndicator()))
          : MessageScreen(
              title: state.problem == 'offline' ? t.offlineTitle : t.errorTitle,
              body: refusal(t, state.problem!),
              label: t.retry,
              onPressed: refresh,
            );
    }

    final ready = jobs.where((j) => j.state == LaundryJobStateEnum.ready);
    final coming = jobs.where(
      (j) =>
          j.state == LaundryJobStateEnum.incoming &&
          j.bagLetters.isEmpty &&
          !j.onHold,
    );
    final todo = jobs.where(
      (j) =>
          !ready.contains(j) &&
          !coming.contains(j) &&
          j.state != LaundryJobStateEnum.collected,
    );
    return ThiyabiScreen(
      onRefresh: () {
        ref.invalidate(moneyProvider);
        return ref.read(jobsProvider.notifier).refresh();
      },
      header: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  state.me == null
                      ? t.tabJobs
                      : t.laundryNamed(nameOf(t, state.me!.name)),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: thiyabiText(21, FontWeight.w700, color: Colors.white),
                ),
                Text(
                  formatDay(now, localeOf(t)),
                  style: thiyabiText(
                    12,
                    FontWeight.w400,
                    color: ThiyabiColors.onNavy,
                  ),
                ),
              ],
            ),
          ),
          ThiyabiRoundButton(
            icon: ThiyabiIcons.globe,
            label: t.otherLanguage,
            onPressed: ref.read(localeProvider.notifier).toggle,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (state.problem != null) ...[
            _Note(text: t.offlineJobs, icon: ThiyabiIcons.cloudOff),
            const SizedBox(height: 12),
          ],
          if (state.me?.acceptingJobs == false) ...[
            _Note(text: t.paused, icon: ThiyabiIcons.power),
            const SizedBox(height: 12),
          ],
          if (ref.watch(moneyProvider).value case final money?) ...[
            ThiyabiRow(
              icon: ThiyabiIcons.cash,
              tone: BadgeTone.green,
              title: formatMoney(money.earnings.total, localeOf(t)),
              second: t.moneyWaiting,
              trailing: const Icon(ThiyabiIcons.chevronRight, size: 18),
              onTap: () => context.go('/money'),
            ),
            const SizedBox(height: 18),
          ],
          if (todo.isEmpty && ready.isEmpty && coming.isEmpty)
            Padding(
              padding: const EdgeInsetsDirectional.symmetric(vertical: 56),
              child: Column(
                children: [
                  const ThiyabiIconDisc(
                    icon: ThiyabiIcons.clean,
                    tone: BadgeTone.green,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    t.noJobs,
                    style: ThiyabiText.body,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          for (final (title, list) in [
            (t.sectionTodo, todo),
            (t.sectionReady, ready),
            (t.sectionComing, coming),
          ])
            if (list.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 2, bottom: 8),
                child: Text(title, style: thiyabiText(14, FontWeight.w600)),
              ),
              for (final (i, job) in list.indexed) ...[
                JobCard(
                  job: job,
                  now: now,
                  first: i == 0 && title == t.sectionTodo,
                ),
                const SizedBox(height: 10),
              ],
              const SizedBox(height: 10),
            ],
          ThiyabiButton.outline(
            label: t.historyTitle,
            icon: ThiyabiIcons.orders,
            onPressed: () => context.push('/history'),
          ),
        ],
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.text, required this.icon});

  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsetsDirectional.all(12),
    decoration: const BoxDecoration(
      color: ThiyabiColors.amberSoft,
      borderRadius: ThiyabiRadius.control,
    ),
    child: Row(
      children: [
        Icon(icon, size: 18),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: thiyabiText(13, FontWeight.w600))),
      ],
    ),
  );
}

/// Ready cannot be taken back: the driver comes. So it is asked once.
Future<bool> sureItIsReady(BuildContext context, LaundryJob job) async {
  final t = L10n.of(context);
  final sure = await showModalBottomSheet<bool>(
    context: context,
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(t.readyTitle, style: thiyabiText(20, FontWeight.w700)),
            const SizedBox(height: 4),
            Text(
              '${isolate(job.code)} · ${t.readyBody(t.pieceCount(job.pieces ?? 0))}',
              style: ThiyabiText.body,
            ),
            const SizedBox(height: 18),
            ThiyabiButton(
              label: t.readyYes,
              icon: ThiyabiIcons.check,
              onPressed: () => Navigator.pop(context, true),
            ),
            const SizedBox(height: 10),
            ThiyabiButton.outline(
              label: t.notYet,
              onPressed: () => Navigator.pop(context, false),
            ),
          ],
        ),
      ),
    ),
  );
  return sure ?? false;
}

/// One job and the one thing to do with it. A tap anywhere else opens all of it.
/// The button follows the state.
class JobCard extends ConsumerStatefulWidget {
  const JobCard({
    super.key,
    required this.job,
    required this.now,
    required this.first,
  });

  final LaundryJob job;
  final DateTime now;

  /// The most urgent one has the navy border.
  final bool first;

  @override
  ConsumerState<JobCard> createState() => _JobCardState();
}

class _JobCardState extends ConsumerState<JobCard> {
  bool _busy = false;

  Future<void> _ready() async {
    final t = L10n.of(context);
    if (!await sureItIsReady(context, widget.job) || !mounted) return;
    setState(() => _busy = true);
    final code = await ref
        .read(jobsProvider.notifier)
        .ready(widget.job.orderId);
    if (!mounted) return;
    setState(() => _busy = false);
    if (code == null) {
      ref.invalidate(moneyProvider);
      // The code for the driver, in large digits.
      unawaited(context.push('/jobs/${widget.job.orderId}'));
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(refusal(t, code))));
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final job = widget.job;
    final (label, tone) = badgeOf(t, job);
    final state = job.state;
    final editable = job.countEditableUntil;
    final ready = state == LaundryJobStateEnum.ready;
    void open(String page) => context.push('/jobs/${job.orderId}/$page');
    return ThiyabiCard(
      selected: widget.first,
      onTap: () => context.push('/jobs/${job.orderId}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  isolate(job.code),
                  style: thiyabiText(16, FontWeight.w600),
                ),
              ),
              ThiyabiBadge(label: label, tone: tone),
              const SizedBox(width: 8),
              const Icon(
                ThiyabiIcons.chevronRight,
                size: 18,
                color: ThiyabiColors.muted,
              ),
            ],
          ),
          const SizedBox(height: 2),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  [
                    if (job.bagLetters.isNotEmpty)
                      t.bagCount(job.bagLetters.length),
                    if (job.pieces case final pieces?) t.pieceCount(pieces),
                    if (ready) t.driverComes,
                    if (state == LaundryJobStateEnum.incoming &&
                        job.bagLetters.isEmpty)
                      t.notCollectedYet,
                  ].join(' · '),
                  style: ThiyabiText.second,
                ),
              ),
              if (job.amount case final amount?) ...[
                const SizedBox(width: 12),
                Text(
                  formatMoney(amount, localeOf(t)),
                  style: thiyabiText(15, FontWeight.w700),
                ),
              ],
            ],
          ),
          if (!ready)
            Text(
              dueOf(t, job.dueAt, widget.now),
              style: thiyabiText(
                13,
                FontWeight.w600,
                color: dueColor(job.dueAt, widget.now),
                height: 1.45,
              ),
            ),
          if (job.onHold) ...[
            const SizedBox(height: 10),
            Text(
              t.holdBody,
              style: thiyabiText(14, FontWeight.w400, height: 1.45),
            ),
            const SizedBox(height: 10),
            const CallThiyabi(),
          ] else ...[
            if (ready && job.collectionCode != null) ...[
              const SizedBox(height: 10),
              JobCode(code: job.collectionCode!),
            ],
            if (state == LaundryJobStateEnum.incoming &&
                job.bagLetters.isNotEmpty) ...[
              const SizedBox(height: 12),
              ThiyabiButton(label: t.receive, onPressed: () => open('receive')),
            ],
            if (state == LaundryJobStateEnum.toCount) ...[
              const SizedBox(height: 12),
              ThiyabiButton(
                label: t.countTitle,
                onPressed: () => open('count'),
              ),
            ],
            if (state == LaundryJobStateEnum.washing) ...[
              const SizedBox(height: 12),
              ThiyabiButton(
                label: t.washingDone,
                onPressed: _busy ? null : _ready,
              ),
              const SizedBox(height: 2),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                children: [
                  if (editable != null && editable.isAfter(widget.now))
                    TextButton(
                      onPressed: () => open('count'),
                      child: Text(
                        t.fixCountUntil(hourAndMinutes(t, editable)),
                        style: thiyabiText(13, FontWeight.w600),
                      ),
                    ),
                  TextButton(
                    onPressed: () => open('issue'),
                    child: Text(
                      t.problem,
                      style: thiyabiText(13, FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ],
      ),
    );
  }
}

/// The code the driver must hear: large enough to read across a counter.
class JobCode extends StatelessWidget {
  const JobCode({super.key, required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 16,
        vertical: 12,
      ),
      decoration: const BoxDecoration(
        color: ThiyabiColors.navy,
        borderRadius: ThiyabiRadius.control,
      ),
      child: Column(
        children: [
          Text(
            t.sayCode,
            textAlign: TextAlign.center,
            style: thiyabiText(
              12,
              FontWeight.w400,
              color: ThiyabiColors.onNavy,
            ),
          ),
          Directionality(
            textDirection: TextDirection.ltr,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                code.split('').join(' '),
                semanticsLabel: code.split('').join(' '),
                style: thiyabiText(
                  38,
                  FontWeight.w700,
                  color: ThiyabiColors.amber,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Calls the team, when it gave its number.
class CallThiyabi extends ConsumerWidget {
  const CallThiyabi({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final phone = ref.watch(jobsProvider.select((s) => s.supportPhone));
    return phone == null
        ? const SizedBox.shrink()
        : ThiyabiButton.outline(
            label: L10n.of(context).callThiyabi,
            icon: ThiyabiIcons.phone,
            onPressed: () => ref.read(callProvider)(phone),
          );
  }
}

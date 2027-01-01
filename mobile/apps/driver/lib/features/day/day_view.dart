import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tayy_core/tayy_core.dart';
import 'package:tayy_ui/tayy_ui.dart';

import '../../calls.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../words.dart';
import '../start/start_gate.dart';
import 'day.dart';
import 'day_controller.dart';

/// Screen 2, جولة اليوم: saved on the phone, readable without network.
class DayView extends ConsumerStatefulWidget {
  const DayView({super.key});

  @override
  ConsumerState<DayView> createState() => _DayViewState();
}

class _DayViewState extends ConsumerState<DayView> {
  late final Timer _timer;
  late final AppLifecycleListener _life;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    void refresh() => ref.read(dayProvider.notifier).refresh().ignore();
    Future.microtask(refresh);
    // Dispatch may move a stop at any time. A message will say so in phase 6; until then, ask every minute.
    _timer = Timer.periodic(const Duration(minutes: 1), (_) => refresh());
    _life = AppLifecycleListener(onResume: refresh);
  }

  @override
  void dispose() {
    _timer.cancel();
    _life.dispose();
    super.dispose();
  }

  void _say(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  Future<void> _setDuty(bool onDuty) async {
    final t = L10n.of(context);
    setState(() => _busy = true);
    final code = await ref.read(dayProvider.notifier).setDuty(onDuty);
    if (!mounted) return;
    setState(() => _busy = false);
    if (code != null) _say(refusal(t, code));
  }

  /// Starts the stop, or opens the one that was started.
  Future<void> _next(Day day, DayStop stop) async {
    final t = L10n.of(context);
    if (stop.status == 'pending' && stop.hasDetails) {
      if (!day.onDuty) return _say(t.error_off_duty);
      setState(() => _busy = true);
      final code = await ref.read(dayProvider.notifier).act(stop, 'start');
      if (!mounted) return;
      setState(() => _busy = false);
      if (code != null) return _say(refusal(t, code));
    }
    unawaited(context.push('/stop/${stop.id}'));
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final state = ref.watch(dayProvider);
    final day = state.day;
    void refresh() => ref.read(dayProvider.notifier).refresh().ignore();
    if (day == null) {
      return state.problem == null
          ? const Scaffold(body: Center(child: CircularProgressIndicator()))
          : MessageScreen(
              title: state.problem == 'offline' ? t.offlineTitle : t.errorTitle,
              body: refusal(t, state.problem!),
              label: t.retry,
              onPressed: refresh,
            );
    }

    final next = day.next;
    final later = [
      for (final stop in day.stops)
        if (stop.isOpen && stop.id != next?.id) stop,
    ];
    final over = day.stops.where((stop) => !stop.isOpen).toList();
    return TayyScreen(
      onRefresh: ref.read(dayProvider.notifier).refresh,
      header: _Header(day: day, onDuty: _busy ? null : _setDuty),
      bottom: next == null
          ? null
          : TayyButton(
              label: next.status == 'pending' ? t.startNext : t.continueStop,
              large: true,
              onPressed: _busy ? null : () => _next(day, next),
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final action in state.refused) ...[
            _Stuck(day: day, action: action),
            const SizedBox(height: 12),
          ],
          if (state.unsent > state.refused.length) ...[
            _Note(text: t.unsent(state.unsent - state.refused.length)),
            const SizedBox(height: 12),
          ] else if (state.problem == 'offline') ...[
            _Note(text: t.offlineRound),
            const SizedBox(height: 12),
          ],
          if (day.stops.isEmpty)
            Padding(
              padding: const EdgeInsetsDirectional.symmetric(vertical: 48),
              child: Text(
                t.noStops,
                style: TayyText.body,
                textAlign: TextAlign.center,
              ),
            ),
          if (next != null) ...[
            Text(t.now, style: TayyText.name),
            const SizedBox(height: 8),
            _NowCard(
              stop: next,
              then: day.following(next),
              onTap: () => context.push('/stop/${next.id}'),
            ),
            const SizedBox(height: 20),
          ],
          if (later.isNotEmpty) ...[
            Text(t.later, style: TayyText.name),
            const SizedBox(height: 8),
          ],
          for (final (i, stop) in later.indexed) ...[
            _StopCard(
              number: i + (next == null ? 1 : 2),
              stop: stop,
              onTap: stop.hasDetails
                  ? () => context.push('/stop/${stop.id}')
                  : null,
            ),
            const SizedBox(height: 10),
          ],
          if (over.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(t.finished, style: TayyText.name),
            const SizedBox(height: 8),
          ],
          for (final stop in over) ...[
            _StopCard(stop: stop),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header({required this.day, required this.onDuty});

  final Day day;
  final ValueChanged<bool>? onDuty;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = L10n.of(context);
    Widget count(String value, String label, {bool first = false}) => Expanded(
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: tayyText(
                26,
                FontWeight.w700,
                color: first ? TayyColors.amber : Colors.white,
              ),
            ),
          ),
          Text(
            label,
            style: tayyText(12, FontWeight.w400, color: TayyColors.line),
          ),
        ],
      ),
    );
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: TayyHeader(title: day.name)),
            const SizedBox(width: 12),
            Semantics(
              toggled: day.onDuty,
              button: true,
              child: Material(
                color: day.onDuty
                    ? BadgeTone.green.background
                    : TayyColors.navyRaised,
                borderRadius: TayyRadius.control,
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onDuty == null ? null : () => onDuty!(!day.onDuty),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: 14,
                      vertical: 14,
                    ),
                    child: Text(
                      '● ${day.onDuty ? t.onDuty : t.offDuty}',
                      style: tayyText(
                        13,
                        FontWeight.w600,
                        color: day.onDuty
                            ? BadgeTone.green.text
                            : TayyColors.line,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        Row(
          children: [
            Expanded(
              child: Text(
                formatDay(ref.read(clockProvider)(), localeOf(t)),
                style: tayyText(13, FontWeight.w400, color: TayyColors.line),
              ),
            ),
            TextButton.icon(
              onPressed: ref.read(localeProvider.notifier).toggle,
              icon: const Icon(
                Icons.language,
                size: 18,
                color: TayyColors.amber,
              ),
              label: Text(
                t.otherLanguage,
                style: tayyText(15, FontWeight.w600, color: TayyColors.amber),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            count('${day.remaining}', t.remaining, first: true),
            count('${day.done}', t.done),
            count(formatNumber(day.cash), t.cashHeld),
          ],
        ),
      ],
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsetsDirectional.all(12),
    decoration: const BoxDecoration(
      color: TayyColors.amberSoft,
      borderRadius: TayyRadius.control,
    ),
    child: Row(
      children: [
        const Icon(Icons.cloud_off_outlined, size: 18),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: tayyText(14, FontWeight.w600))),
      ],
    ),
  );
}

/// The world changed while the phone was away: one sentence, and whom to call.
class _Stuck extends ConsumerWidget {
  const _Stuck({required this.day, required this.action});

  final Day day;
  final QueuedAction action;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = L10n.of(context);
    final code = day.find(action.target)?.orderCode;
    return TayyCard(
      selected: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            code == null ? t.stuckTitle : t.stuckOrder(isolate(code)),
            style: tayyText(16, FontWeight.w600, color: TayyColors.error),
          ),
          const SizedBox(height: 4),
          Text(refusal(t, action.refused!), style: TayyText.body),
          const SizedBox(height: 12),
          if (day.dispatchPhone case final phone?)
            TayyButton(
              label: t.callDispatch,
              large: true,
              onPressed: () => ref.read(callProvider)(phone),
            ),
          const SizedBox(height: 8),
          TayyButton.outline(
            label: t.settled,
            large: true,
            onPressed: () =>
                ref.read(dayProvider.notifier).forget(action.group),
          ),
        ],
      ),
    );
  }
}

/// What to do now, large: one picture, one sentence, where, and where the bags go next.
class _NowCard extends StatelessWidget {
  const _NowCard({required this.stop, required this.then, required this.onTap});

  final DayStop stop;
  final DayStop? then;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final (_, tone) = kindOf(t, stop.kind);
    Widget line(IconData icon, String text) => Padding(
      padding: const EdgeInsetsDirectional.only(top: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: TayyColors.muted),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: tayyText(15, FontWeight.w400))),
        ],
      ),
    );
    return TayyCard(
      selected: true,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              TayyIconDisc(icon: iconOf(stop.kind), tone: tone),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  taskOf(t, stop),
                  style: tayyText(20, FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          if (stop.line case final address?)
            line(Icons.place_outlined, address),
          line(Icons.schedule, secondOf(t, stop)),
          if (then case final next?)
            line(
              Icons.arrow_forward, // points the other way in Arabic by itself
              t.thenTo(next.atLaundry ? laundryOf(t, next.title) : next.title),
            ),
        ],
      ),
    );
  }
}

/// A stop that comes later, with its number, or one that is over.
class _StopCard extends StatelessWidget {
  const _StopCard({required this.stop, this.number, this.onTap});

  final int? number;
  final DayStop stop;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final (label, tone) = switch (stop.status) {
      'done' || 'handed_over' => (t.stop_done, BadgeTone.green),
      'failed' => (t.stop_failed, BadgeTone.red),
      _ => kindOf(t, stop.kind),
    };
    return Opacity(
      opacity: stop.isOpen ? 1 : 0.55,
      child: TayyCard(
        onTap: onTap,
        child: Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: TayyColors.navy,
              child: number == null
                  ? Icon(
                      stop.isDone ? Icons.check : Icons.close,
                      size: 18,
                      color: Colors.white,
                    )
                  : Text(
                      '$number',
                      style: tayyText(14, FontWeight.w600, color: Colors.white),
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(taskOf(t, stop), style: TayyText.name),
                  Text(secondOf(t, stop), style: TayyText.second),
                ],
              ),
            ),
            const SizedBox(width: 8),
            TayyBadge(label: label, tone: tone),
          ],
        ),
      ),
    );
  }
}

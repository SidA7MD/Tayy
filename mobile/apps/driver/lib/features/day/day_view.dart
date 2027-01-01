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
    final missions = day.missions;
    final current = missions.where((m) => next != null && m.has(next));
    final later = missions.where((m) => m.isOpen && !current.contains(m));
    final over = missions.where((m) => !m.isOpen);
    return TayyScreen(
      onRefresh: ref.read(dayProvider.notifier).refresh,
      header: _Header(day: day, onDuty: _busy ? null : _setDuty),
      bottom: !day.onDuty
          ? TayyButton(
              label: t.goOnDuty,
              large: true,
              onPressed: _busy ? null : () => _setDuty(true),
            )
          : next == null
          ? null
          : TayyButton(
              label: current.first.isBegun ? t.continueMission : t.startMission,
              large: true,
              onPressed: _busy ? null : () => _next(day, next),
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!day.onDuty) ...[const _OffDuty(), const SizedBox(height: 16)],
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
          for (final mission in current) ...[
            Text(t.now, style: TayyText.name),
            const SizedBox(height: 8),
            _MissionCard(mission: mission, next: next, large: true),
            const SizedBox(height: 20),
          ],
          if (later.isNotEmpty) ...[
            Text(t.later, style: TayyText.name),
            const SizedBox(height: 8),
          ],
          for (final mission in later) ...[
            _MissionCard(mission: mission),
            const SizedBox(height: 10),
          ],
          if (over.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(t.finished, style: TayyText.name),
            const SizedBox(height: 8),
          ],
          for (final mission in over) ...[
            Opacity(opacity: 0.55, child: _MissionCard(mission: mission)),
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
            _DutyLight(on: day.onDuty, onChanged: onDuty),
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

/// The light at the top of the round: green while the driver works. A tap turns it on or off.
class _DutyLight extends StatelessWidget {
  const _DutyLight({required this.on, required this.onChanged});

  final bool on;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    return Semantics(
      toggled: on,
      button: true,
      child: Material(
        color: on ? BadgeTone.green.background : TayyColors.navyRaised,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.all(Radius.circular(999)),
          side: BorderSide(color: on ? TayyColors.live : TayyColors.muted),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onChanged == null ? null : () => onChanged!(!on),
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _Lamp(on: on, size: 16),
                const SizedBox(width: 8),
                Text(
                  on ? t.onDuty : t.offDuty,
                  style: tayyText(
                    14,
                    FontWeight.w600,
                    color: on ? BadgeTone.green.text : TayyColors.line,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Lamp extends StatelessWidget {
  const _Lamp({required this.on, required this.size});

  final bool on;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: on ? TayyColors.live : TayyColors.muted,
      boxShadow: on
          ? const [
              BoxShadow(color: TayyColors.live, blurRadius: 8, spreadRadius: 1),
            ]
          : null,
    ),
  );
}

/// Nothing starts until the light is green, so this comes before everything else.
class _OffDuty extends StatelessWidget {
  const _OffDuty();

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    return TayyCard(
      selected: true,
      child: Row(
        children: [
          const _Lamp(on: false, size: 28),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t.lightOff, style: tayyText(18, FontWeight.w700)),
                const SizedBox(height: 2),
                Text(t.lightOffBody, style: TayyText.body),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A mission from one side to the other: where the bags are taken, and where they are brought. The leg to do now is the
/// one with the amber number.
class _MissionCard extends StatelessWidget {
  const _MissionCard({required this.mission, this.next, this.large = false});

  final Mission mission;
  final DayStop? next;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final legs = mission.legs;
    return TayyCard(
      selected: large,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, leg) in legs.indexed) ...[
            if (i > 0)
              const Align(
                alignment: AlignmentDirectional.centerStart,
                child: Padding(
                  padding: EdgeInsetsDirectional.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  child: Icon(
                    Icons.arrow_downward,
                    size: 20,
                    color: TayyColors.muted,
                  ),
                ),
              ),
            _Leg(
              number: i + 1,
              stop: leg,
              now: leg.id == next?.id,
              large: large,
            ),
          ],
        ],
      ),
    );
  }
}

class _Leg extends StatelessWidget {
  const _Leg({
    required this.number,
    required this.stop,
    required this.now,
    required this.large,
  });

  final int number;
  final DayStop stop;
  final bool now;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final closed = !stop.isOpen;
    final ink = now ? TayyColors.navy : Colors.white;
    return InkWell(
      onTap: stop.isOpen && stop.hasDetails
          ? () => context.push('/stop/${stop.id}')
          : null,
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(vertical: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: stop.isDone
                  ? BadgeTone.green.text
                  : stop.status == 'failed'
                  ? TayyColors.error
                  : now
                  ? TayyColors.amber
                  : TayyColors.navy,
              child: closed
                  ? Icon(
                      stop.isDone ? Icons.check : Icons.close,
                      size: 18,
                      color: Colors.white,
                    )
                  : Text(
                      '$number',
                      style: tayyText(14, FontWeight.w700, color: ink),
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    taskOf(t, stop),
                    style: tayyText(
                      large ? 18 : 16,
                      now ? FontWeight.w700 : FontWeight.w600,
                    ),
                  ),
                  if (large && stop.isOpen)
                    if (stop.line case final address?)
                      Text(address, style: TayyText.body),
                  if (stop.status == 'failed')
                    Text(
                      t.stop_failed,
                      style: tayyText(
                        13,
                        FontWeight.w600,
                        color: TayyColors.error,
                      ),
                    )
                  else if (!stop.isDone)
                    Text(secondOf(t, stop), style: TayyText.second),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(iconOf(stop.kind), size: 24, color: TayyColors.muted),
          ],
        ),
      ),
    );
  }
}

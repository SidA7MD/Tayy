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
              icon: TayyIcons.power,
              onPressed: _busy ? null : () => _setDuty(true),
            )
          : next == null
          ? null
          : TayyButton(
              label: next.status == 'pending'
                  ? goTo(t, next)
                  : t.continueMission,
              icon: TayyIcons.go,
              onPressed: _busy ? null : () => _next(day, next),
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Nothing starts until the light is green, so this comes before everything else.
          if (!day.onDuty) ...[
            TayyRow(
              icon: TayyIcons.power,
              tone: BadgeTone.orange,
              title: t.lightOff,
              second: t.lightOffBody,
            ),
            const SizedBox(height: 16),
          ],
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
            _Title(t.now),
            _MissionCard(mission: mission, next: day.onDuty ? next : null),
            const SizedBox(height: 18),
          ],
          if (later.isNotEmpty) _Title(t.later),
          for (final mission in later) ...[
            _MissionCard(mission: mission),
            const SizedBox(height: 10),
          ],
          if (over.isNotEmpty) ...[
            const SizedBox(height: 8),
            _Title(t.finished),
          ],
          for (final mission in over) ...[
            _MissionCard(mission: mission),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(start: 2, bottom: 8),
    child: Text(text, style: tayyText(14, FontWeight.w600)),
  );
}

class _Header extends ConsumerWidget {
  const _Header({required this.day, required this.onDuty});

  final Day day;
  final ValueChanged<bool>? onDuty;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = L10n.of(context);
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    day.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tayyText(18, FontWeight.w600, color: Colors.white),
                  ),
                  Text(
                    formatDay(ref.read(clockProvider)(), localeOf(t)),
                    style: tayyText(
                      12,
                      FontWeight.w400,
                      color: TayyColors.onNavy,
                    ),
                  ),
                ],
              ),
            ),
            TayyRoundButton(
              icon: TayyIcons.globe,
              label: t.otherLanguage,
              onPressed: ref.read(localeProvider.notifier).toggle,
            ),
            const SizedBox(width: 4),
            _DutyLight(on: day.onDuty, onChanged: onDuty),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            _Count('${day.remaining}', t.remaining, color: TayyColors.amber),
            const _Divider(),
            _Count('${day.done}', t.done),
            const _Divider(),
            _Count(formatNumber(day.cash), t.cashHeld),
          ],
        ),
      ],
    );
  }
}

class _Count extends StatelessWidget {
  const _Count(this.value, this.label, {this.color = Colors.white});

  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: tayyText(21, FontWeight.w700, color: color),
          ),
        ),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: tayyText(12, FontWeight.w400, color: TayyColors.onNavy),
        ),
      ],
    ),
  );
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) =>
      Container(width: 1, height: 32, color: TayyColors.navyLine);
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
        const Icon(TayyIcons.cloudOff, size: 18),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: tayyText(13, FontWeight.w600))),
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
            style: tayyText(15, FontWeight.w600, color: TayyColors.error),
          ),
          const SizedBox(height: 4),
          Text(refusal(t, action.refused!), style: TayyText.body),
          const SizedBox(height: 12),
          if (day.dispatchPhone case final phone?)
            TayyButton(
              label: t.callDispatch,
              icon: TayyIcons.phone,
              onPressed: () => ref.read(callProvider)(phone),
            ),
          const SizedBox(height: 8),
          TayyButton.outline(
            label: t.settled,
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
      child: InkWell(
        onTap: onChanged == null ? null : () => onChanged!(!on),
        borderRadius: const BorderRadius.all(Radius.circular(999)),
        // 36 to the eye, 48 to the finger.
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(vertical: 6),
          child: Container(
            constraints: const BoxConstraints(minHeight: 36),
            padding: const EdgeInsetsDirectional.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: on ? BadgeTone.green.background : null,
              borderRadius: const BorderRadius.all(Radius.circular(999)),
              border: on ? null : Border.all(color: TayyColors.navyLine),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: on ? TayyColors.live : TayyColors.muted,
                  ),
                ),
                const SizedBox(width: 7),
                Text(
                  on ? t.onDuty : t.offDuty,
                  style: tayyText(
                    13,
                    FontWeight.w600,
                    color: on ? BadgeTone.green.text : TayyColors.onNavy,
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

/// A mission from one side to the other: where the bags are taken, and where they are brought, joined by a line. The leg
/// to do now has the amber number, and its card the navy border.
class _MissionCard extends StatelessWidget {
  const _MissionCard({required this.mission, this.next});

  final Mission mission;
  final DayStop? next;

  @override
  Widget build(BuildContext context) {
    final legs = mission.legs;
    return Material(
      color: TayyColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: TayyRadius.card,
        side: BorderSide(
          color: next == null ? TayyColors.line : TayyColors.navy,
          width: next == null ? 1 : 1.3,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, leg) in legs.indexed)
            _Leg(
              number: i + 1,
              stop: leg,
              now: leg.id == next?.id,
              first: i == 0,
              last: i == legs.length - 1,
            ),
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
    required this.first,
    required this.last,
  });

  final int number;
  final DayStop stop;
  final bool now;
  final bool first;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final (kind, tone) = kindOf(t, stop.kind);
    return InkWell(
      onTap: stop.isOpen && stop.hasDetails
          ? () => context.push('/stop/${stop.id}')
          : null,
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(horizontal: 14),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Number(
                number: number,
                stop: stop,
                now: now,
                first: first,
                last: last,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsetsDirectional.symmetric(vertical: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        placeOf(t, stop),
                        style: tayyText(
                          15,
                          FontWeight.w600,
                          color: stop.isOpen
                              ? TayyColors.navy
                              : TayyColors.muted,
                          height: 1.5,
                        ),
                      ),
                      if (now)
                        if (stop.line case final address?)
                          Text(address, style: tayyText(13, FontWeight.w400)),
                      if (stop.status == 'failed')
                        Text(
                          t.stop_failed,
                          style: tayyText(
                            12,
                            FontWeight.w600,
                            color: TayyColors.error,
                          ),
                        )
                      else if (!stop.isDone)
                        Text(
                          secondOf(t, stop),
                          style: tayyText(
                            12,
                            FontWeight.w400,
                            color: TayyColors.muted,
                            height: 1.5,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Align(
                alignment: AlignmentDirectional.topCenter,
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(top: 12),
                  child: TayyBadge(label: kind, tone: tone),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The number of a leg, on the line that joins it to the other one.
class _Number extends StatelessWidget {
  const _Number({
    required this.number,
    required this.stop,
    required this.now,
    required this.first,
    required this.last,
  });

  final int number;
  final DayStop stop;
  final bool now;
  final bool first;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final closed = !stop.isOpen;
    final fill = stop.isDone
        ? BadgeTone.green.text
        : stop.status == 'failed'
        ? TayyColors.error
        : now
        ? TayyColors.amber
        : TayyColors.card;
    return Column(
      children: [
        Container(
          width: 1.5,
          height: 10,
          color: first ? Colors.transparent : TayyColors.edge,
        ),
        Container(
          width: 26,
          height: 26,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: fill,
            border: closed || now ? null : Border.all(color: TayyColors.edge),
          ),
          child: closed
              ? Icon(
                  stop.isDone ? TayyIcons.check : TayyIcons.close,
                  size: 14,
                  color: Colors.white,
                )
              : Text('$number', style: tayyText(12, FontWeight.w600)),
        ),
        Expanded(
          child: Container(
            width: 1.5,
            color: last ? Colors.transparent : TayyColors.edge,
          ),
        ),
      ],
    );
  }
}

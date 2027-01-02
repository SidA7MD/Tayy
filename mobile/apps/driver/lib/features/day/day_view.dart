import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:thiyabi_core/thiyabi_core.dart';
import 'package:thiyabi_ui/thiyabi_ui.dart';

import '../../calls.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../words.dart';
import '../start/start_gate.dart';
import '../stop/visit_lines.dart';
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
    // Dispatch gave him something while the app was open, or since it was last read.
    ref.listen(dayProvider.select((s) => s.server), (before, after) {
      if (before == null || after == null) return;
      final more = after.work.difference(before.work).length;
      if (more > 0) thiyabiNotice(context, t.newMissions(more));
    });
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
    return ThiyabiScreen(
      onRefresh: ref.read(dayProvider.notifier).refresh,
      header: _Header(day: day, onDuty: _busy ? null : _setDuty),
      bottom: !day.onDuty
          ? ThiyabiButton(
              label: t.goOnDuty,
              icon: ThiyabiIcons.power,
              onPressed: _busy ? null : () => _setDuty(true),
            )
          : next == null
          ? null
          : ThiyabiButton(
              label: next.status == 'pending'
                  ? goTo(t, next)
                  : t.continueMission,
              icon: ThiyabiIcons.go,
              onPressed: _busy ? null : () => _next(day, next),
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Nothing starts until the light is green, so this comes before everything else.
          if (!day.onDuty) ...[
            ThiyabiRow(
              icon: ThiyabiIcons.power,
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
          if (day.remaining == 0) ...[
            _NothingLeft(day: day),
            const SizedBox(height: 20),
          ] else if (day.waiting > 0) ...[
            _Note(text: waitingOf(t, day)),
            const SizedBox(height: 12),
          ],
          for (final (i, part) in day.trip.indexed) ...[
            _Part(
              number: i + 1,
              part: part,
              day: day,
              next: day.onDuty ? next : null,
            ),
            const SizedBox(height: 14),
          ],
          if (day.coming.isNotEmpty) ...[
            const SizedBox(height: 18),
            Text(t.comingTitle, style: thiyabiText(17, FontWeight.w700)),
            const SizedBox(height: 2),
            Text(t.comingHint, style: ThiyabiText.second),
            const SizedBox(height: 12),
          ],
          for (final later in day.coming) ...[
            _Title(
              sentence(
                formatDay(
                  DateTime.utc(later.day.year, later.day.month, later.day.day),
                  localeOf(t),
                ),
              ),
            ),
            for (final mission in later.missions) ...[
              _MissionCard(mission: mission),
              const SizedBox(height: 10),
            ],
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}

/// No door is left: says so, what comes next and when, and the money that he still holds.
class _NothingLeft extends StatelessWidget {
  const _NothingLeft({required this.day});

  final Day day;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final worked = day.done > 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ThiyabiCard(
          child: Column(
            children: [
              ThiyabiIconDisc(
                icon: worked ? ThiyabiIcons.check : ThiyabiIcons.clock,
                tone: worked ? BadgeTone.green : BadgeTone.orange,
              ),
              const SizedBox(height: 10),
              Text(
                worked ? t.allDone : t.nothingYet,
                style: thiyabiText(18, FontWeight.w700),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                day.waiting > 0 ? waitingOf(t, day) : t.noWaiting,
                style: ThiyabiText.body,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        if (worked && day.cash > 0) ...[
          const SizedBox(height: 10),
          ThiyabiRow(
            icon: ThiyabiIcons.cash,
            tone: BadgeTone.green,
            title: t.cashToGive,
            second: formatMoney(day.cash, localeOf(t)),
            onTap: () => context.go('/cash'),
          ),
        ],
      ],
    );
  }
}

class _Title extends StatelessWidget {
  const _Title(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(start: 2, bottom: 8),
    child: Text(text, style: thiyabiText(14, FontWeight.w600)),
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
                    style: thiyabiText(
                      18,
                      FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    formatDay(ref.read(clockProvider)(), localeOf(t)),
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
            const SizedBox(width: 4),
            _DutyLight(on: day.onDuty, onChanged: onDuty),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            _Count('${day.remaining}', t.remaining, color: ThiyabiColors.amber),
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
            style: thiyabiText(21, FontWeight.w700, color: color),
          ),
        ),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: thiyabiText(12, FontWeight.w400, color: ThiyabiColors.onNavy),
        ),
      ],
    ),
  );
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) =>
      Container(width: 1, height: 32, color: ThiyabiColors.navyLine);
}

class _Note extends StatelessWidget {
  const _Note({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsetsDirectional.all(12),
    decoration: const BoxDecoration(
      color: ThiyabiColors.amberSoft,
      borderRadius: ThiyabiRadius.control,
    ),
    child: Row(
      children: [
        const Icon(ThiyabiIcons.cloudOff, size: 18),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: thiyabiText(13, FontWeight.w600))),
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
    return ThiyabiCard(
      selected: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            code == null ? t.stuckTitle : t.stuckOrder(isolate(code)),
            style: thiyabiText(15, FontWeight.w600, color: ThiyabiColors.error),
          ),
          const SizedBox(height: 4),
          Text(refusal(t, action.refused!), style: ThiyabiText.body),
          const SizedBox(height: 12),
          if (day.dispatchPhone case final phone?)
            ThiyabiButton(
              label: t.callDispatch,
              icon: ThiyabiIcons.phone,
              onPressed: () => ref.read(callProvider)(phone),
            ),
          const SizedBox(height: 8),
          ThiyabiButton.outline(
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
              border: on ? null : Border.all(color: ThiyabiColors.navyLine),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: on ? ThiyabiColors.live : ThiyabiColors.muted,
                  ),
                ),
                const SizedBox(width: 7),
                Text(
                  on ? t.onDuty : t.offDuty,
                  style: thiyabiText(
                    13,
                    FontWeight.w600,
                    color: on ? BadgeTone.green.text : ThiyabiColors.onNavy,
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

/// A mission of a coming day, from one side to the other. The card opens as a whole.
class _MissionCard extends StatelessWidget {
  const _MissionCard({required this.mission});

  final Mission mission;

  @override
  Widget build(BuildContext context) {
    void open() => context.push('/coming/${mission.legs.first.id}');
    return _Frame(
      children: [
        for (final leg in mission.legs) _StopRow(stop: leg, onTap: open),
        InkWell(onTap: open, child: const _Open()),
      ],
    );
  }
}

/// One white card for several rows. The one that holds the next stop has the navy border.
class _Frame extends StatelessWidget {
  const _Frame({required this.children, this.now = false});

  final List<Widget> children;
  final bool now;

  @override
  Widget build(BuildContext context) => Material(
    color: ThiyabiColors.card,
    shape: RoundedRectangleBorder(
      borderRadius: ThiyabiRadius.card,
      side: BorderSide(
        color: now ? ThiyabiColors.navy : ThiyabiColors.line,
        width: now ? 1.3 : 1,
      ),
    ),
    clipBehavior: Clip.antiAlias,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    ),
  );
}

/// One part of the evening: its number, what it is, how far it is, and its doors. Once it is over only its title stays, and
/// what went wrong; a tap shows the rest.
class _Part extends StatefulWidget {
  const _Part({
    required this.number,
    required this.part,
    required this.day,
    required this.next,
  });

  final int number;
  final TripPart part;
  final Day day;
  final DayStop? next;

  @override
  State<_Part> createState() => _PartState();
}

class _PartState extends State<_Part> {
  bool _opened = false;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final _Part(:number, :part, :day, :next) = widget;
    final laundry = part.laundry;
    final now = part.stops.any((stop) => stop.id == next?.id);
    final rows = [
      for (final stop in part.stops)
        if (part.isOpen || _opened || stop.status == 'failed') stop,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          onTap: part.isOpen ? null : () => setState(() => _opened = !_opened),
          child: Padding(
            padding: const EdgeInsetsDirectional.only(
              start: 2,
              top: 4,
              bottom: 8,
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 13,
                  backgroundColor: !part.isOpen
                      ? BadgeTone.green.text
                      : now
                      ? ThiyabiColors.amber
                      : ThiyabiColors.line,
                  child: part.isOpen
                      ? Text('$number', style: thiyabiText(13, FontWeight.w700))
                      : const Icon(
                          ThiyabiIcons.check,
                          size: 14,
                          color: Colors.white,
                        ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    laundry != null
                        ? sentence(laundryOf(t, laundry))
                        : part.kind == StopKind.pickup
                        ? t.part_collect
                        : t.part_deliver,
                    style: thiyabiText(16, FontWeight.w700),
                  ),
                ),
                if (laundry == null)
                  Text(
                    isolate('${part.done} / ${part.doors}'),
                    style: thiyabiText(14, FontWeight.w600),
                  ),
                if (!part.isOpen) ...[
                  const SizedBox(width: 6),
                  RotatedBox(
                    quarterTurns: _opened ? 2 : 0,
                    child: const Icon(ThiyabiIcons.chevronDown, size: 18),
                  ),
                ],
              ],
            ),
          ),
        ),
        if (laundry != null && part.isOpen)
          _LaundryCard(part: part, day: day, now: now)
        else if (rows.isNotEmpty)
          _Frame(
            now: now,
            children: [
              for (final (i, stop) in rows.indexed) ...[
                if (i > 0) const Divider(height: 1, color: ThiyabiColors.line),
                _StopRow(
                  stop: stop,
                  now: stop.id == next?.id,
                  onTap: stop.isOpen && stop.hasDetails
                      ? () => context.push('/stop/${stop.id}')
                      : null,
                ),
              ],
            ],
          ),
      ],
    );
  }
}

/// One visit: what he leaves there, what he takes, and what he must ask for.
class _LaundryCard extends StatelessWidget {
  const _LaundryCard({
    required this.part,
    required this.day,
    required this.now,
  });

  final TripPart part;
  final Day day;
  final bool now;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final open = part.stops.where((stop) => stop.isOpen);
    final first =
        open.where((stop) => !day.isBlocked(stop)).firstOrNull ?? open.first;
    return _Frame(
      now: now,
      children: [
        InkWell(
          onTap: first.hasDetails
              ? () => context.push('/stop/${first.id}')
              : null,
          child: Padding(
            padding: const EdgeInsetsDirectional.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (first.line case final line?)
                  Text(line, style: ThiyabiText.second),
                VisitLines(
                  leave: part.of(StopKind.dropoff),
                  take: part.of(StopKind.collect),
                  notReady: day.notReadyAt(first),
                ),
                if (first.expectedAt case final at?)
                  Text(t.around(hourOf(t, at)), style: ThiyabiText.second),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Says that the card opens. The tap is on the whole card.
class _Open extends StatelessWidget {
  const _Open();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsetsDirectional.symmetric(
      horizontal: 14,
      vertical: 10,
    ),
    decoration: const BoxDecoration(
      border: Border(top: BorderSide(color: ThiyabiColors.line)),
    ),
    child: Row(
      children: [
        Expanded(
          child: Text(
            L10n.of(context).openMission,
            style: thiyabiText(13, FontWeight.w600),
          ),
        ),
        const Icon(ThiyabiIcons.chevronRight, size: 18),
      ],
    ),
  );
}

/// One door: who, where, around when, and how many bags.
class _StopRow extends StatelessWidget {
  const _StopRow({required this.stop, this.now = false, this.onTap});

  final DayStop stop;
  final bool now;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final (kind, tone) = kindOf(t, stop.kind);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        child: Row(
          children: [
            Icon(
              stop.isDone
                  ? ThiyabiIcons.done
                  : stop.status == 'failed'
                  ? ThiyabiIcons.close
                  : ThiyabiIcons.circle,
              size: 22,
              color: stop.isDone
                  ? BadgeTone.green.text
                  : stop.status == 'failed'
                  ? ThiyabiColors.error
                  : now
                  ? ThiyabiColors.amber
                  : ThiyabiColors.edge,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    placeOf(t, stop),
                    style: thiyabiText(
                      15,
                      FontWeight.w600,
                      color: stop.isOpen
                          ? ThiyabiColors.navy
                          : ThiyabiColors.muted,
                      height: 1.5,
                    ),
                  ),
                  if (now)
                    if (stop.line case final address?)
                      Text(address, style: thiyabiText(13, FontWeight.w400)),
                  if (stop.status == 'failed')
                    Text(
                      t.stop_failed,
                      style: thiyabiText(
                        12,
                        FontWeight.w600,
                        color: ThiyabiColors.error,
                      ),
                    )
                  else if (!stop.isDone)
                    Text(
                      secondOf(t, stop),
                      style: thiyabiText(
                        12,
                        FontWeight.w400,
                        color: ThiyabiColors.muted,
                        height: 1.5,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            ThiyabiBadge(label: kind, tone: tone),
          ],
        ),
      ),
    );
  }
}

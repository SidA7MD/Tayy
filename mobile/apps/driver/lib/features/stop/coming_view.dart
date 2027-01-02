import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:thiyabi_core/thiyabi_core.dart';
import 'package:thiyabi_ui/thiyabi_ui.dart';

import '../../calls.dart';
import '../../l10n/app_localizations.dart';
import '../../words.dart';
import '../day/day.dart';
import '../day/day_controller.dart';
import '../start/start_gate.dart';
import 'frame.dart';
import 'way_view.dart';

/// A mission of a coming day: where it goes, whom to call, and the button that does it today when the customer agrees.
class ComingView extends ConsumerStatefulWidget {
  const ComingView({super.key, required this.stopId});

  final String stopId;

  @override
  ConsumerState<ComingView> createState() => _ComingViewState();
}

class _ComingViewState extends ConsumerState<ComingView> {
  /// As it was when it was last there: once it starts it belongs to today, and this page leaves by itself.
  ({DateTime day, Mission mission})? _found;
  bool _busy = false;
  String? _refused;

  Future<void> _do(Future<String?> Function() action, {String? then}) async {
    setState(() {
      _busy = true;
      _refused = null;
    });
    final code = await action();
    if (!mounted) return;
    if (code == null && then != null) {
      context.pushReplacement(then);
      return;
    }
    setState(() {
      _busy = false;
      _refused = code;
    });
  }

  Future<void> _today(DayStop first) async {
    if (!await _customerAgrees(context) || !mounted) return;
    await _do(
      () => ref.read(dayProvider.notifier).startEarly(first),
      then: '/stop/${first.id}',
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final day = ref.watch(dayProvider).day;
    final now = day?.findComing(widget.stopId);
    if (now != null || !_busy) _found = now;
    final found = _found;
    if (day == null || found == null) {
      return MessageScreen(
        title: t.stopClosedTitle,
        body: t.stopClosedBody,
        label: t.backToRound,
        onPressed: () => context.go('/'),
      );
    }
    final mission = found.mission;
    final details = [
      for (final leg in mission.legs) ref.watch(stopDetailsProvider(leg.id)),
    ];
    final legs = [
      for (final (i, leg) in mission.legs.indexed)
        switch (details[i].value) {
          final found? => leg.withDetails(found),
          null => leg,
        },
    ];
    final missing = details.any((d) => d.hasError && !d.hasValue);
    final first = mission.legs.first;
    return StopFrame(
      stop: first,
      steps: false,
      title: taskOf(t, legs.first),
      subtitle: [
        sentence(formatDay(dayOf(found.day), localeOf(t))),
        isolate(first.orderCode),
      ].join(' · '),
      bottom: [
        if (!day.onDuty)
          ThiyabiButton(
            label: t.goOnDuty,
            icon: ThiyabiIcons.power,
            onPressed: _busy
                ? null
                : () => _do(() => ref.read(dayProvider.notifier).setDuty(true)),
          )
        else
          ThiyabiButton(
            label: t.doItToday,
            icon: ThiyabiIcons.go,
            onPressed: _busy ? null : () => _today(first),
          ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final leg in legs) ...[
            _Place(stop: leg),
            const SizedBox(height: 18),
          ],
          Text(
            mission.isWayBack ? t.earlyHint : t.earlyPickupHint,
            style: ThiyabiText.body,
          ),
          RefusalText(_refused ?? (missing ? 'offline' : null)),
        ],
      ),
    );
  }
}

/// One end of the mission, with the way there and the phone.
class _Place extends ConsumerWidget {
  const _Place({required this.stop});

  final DayStop stop;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = L10n.of(context);
    final (kind, tone) = kindOf(t, stop.kind);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ThiyabiCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ThiyabiBadge(label: kind, tone: tone),
              const SizedBox(height: 8),
              Text(placeOf(t, stop), style: thiyabiText(16, FontWeight.w600)),
              Text(secondOf(t, stop), style: ThiyabiText.second),
              if (stop.line case final line?) ...[
                const SizedBox(height: 6),
                Text(line, style: ThiyabiText.body),
              ],
              if (stop.note case final note?)
                Text(note, style: ThiyabiText.body),
            ],
          ),
        ),
        if ((stop.lat, stop.lng) case (final lat?, final lng?)) ...[
          const SizedBox(height: 8),
          ThiyabiButton.outline(
            label: t.openInMaps,
            icon: ThiyabiIcons.mapPin,
            onPressed: () => ref.read(directionsProvider)(lat, lng),
          ),
        ],
        if (stop.phone != null) ...[
          const SizedBox(height: 8),
          CallButton(stop: stop),
        ],
      ],
    );
  }
}

/// The customer chose another day, so the driver says that he has called.
Future<bool> _customerAgrees(BuildContext context) async {
  final t = L10n.of(context);
  final agrees = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(t.earlyTitle, style: thiyabiText(18, FontWeight.w700)),
            const SizedBox(height: 8),
            Text(t.earlyBody, style: ThiyabiText.body),
            const SizedBox(height: 20),
            ThiyabiButton(
              label: t.earlyYes,
              icon: ThiyabiIcons.check,
              onPressed: () => Navigator.pop(context, true),
            ),
            const SizedBox(height: 10),
            ThiyabiButton.outline(
              label: t.earlyNo,
              onPressed: () => Navigator.pop(context, false),
            ),
          ],
        ),
      ),
    ),
  );
  return agrees ?? false;
}

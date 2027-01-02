import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:thiyabi_core/thiyabi_core.dart';
import 'package:thiyabi_ui/thiyabi_ui.dart';

import '../../calls.dart';
import '../../l10n/app_localizations.dart';
import '../../words.dart';
import '../day/day.dart';
import '../day/day_controller.dart';
import 'frame.dart';
import 'visit_lines.dart';

/// Screen 3, الطريق إلى الزبون. The map and the minutes left join it in phase 6, with the position of the driver.
class WayView extends ConsumerStatefulWidget {
  const WayView({super.key, required this.day, required this.stop});

  final Day day;
  final DayStop stop;

  @override
  ConsumerState<WayView> createState() => _WayViewState();
}

class _WayViewState extends ConsumerState<WayView> with Acting {
  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final stop = widget.stop;
    final started = stop.status == 'en_route';
    final blocked = widget.day.isBlocked(stop);
    final then = widget.day.nextAfter(stop);
    final visit = widget.day.visit(stop);
    final leave = [
      for (final s in visit)
        if (s.kind == StopKind.dropoff) s,
    ];
    final take = [
      for (final s in visit)
        if (s.kind == StopKind.collect) s,
    ];
    return StopFrame(
      stop: stop,
      title: leave.isNotEmpty && take.isNotEmpty
          ? t.task_visit(laundryOf(t, stop.title))
          : taskOf(t, stop),
      subtitle: stop.atLaundry
          ? null
          : [secondOf(t, stop), isolate(stop.orderCode)].join(' · '),
      bottom: [
        // He may learn on the way that nobody is there, or that the laundry is closed.
        if (started)
          ThiyabiButton.outline(
            label: stop.atLaundry ? t.laundryProblem : t.customerProblem,
            onPressed: busy
                ? null
                : () => context.push('/stop/${stop.id}/trouble'),
          ),
        ThiyabiButton(
          label: started ? t.arrived : t.setOff,
          onPressed: busy || blocked || (!started && !widget.day.onDuty)
              ? null
              : () => act(stop, started ? 'arrive' : 'start'),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ThiyabiCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(placeOf(t, stop), style: ThiyabiText.second),
                Text(stop.line ?? '', style: thiyabiText(16, FontWeight.w600)),
                if (stop.note case final note?) ...[
                  const SizedBox(height: 8),
                  Text(note, style: ThiyabiText.body),
                ],
                if (stop.atLaundry) ...[
                  const SizedBox(height: 8),
                  VisitLines(
                    leave: leave,
                    take: take,
                    notReady: widget.day.notReadyAt(stop),
                  ),
                ],
              ],
            ),
          ),
          if (then != null) ...[
            const SizedBox(height: 10),
            ThiyabiPromise(
              title: t.thenTitle,
              line: [placeOf(t, then), ?then.line].join(' · '),
            ),
          ],
          const SizedBox(height: 16),
          if ((stop.lat, stop.lng) case (final lat?, final lng?))
            ThiyabiButton.outline(
              label: t.openInMaps,
              icon: ThiyabiIcons.mapPin,
              onPressed: () => ref.read(directionsProvider)(lat, lng),
            ),
          const SizedBox(height: 10),
          CallButton(stop: stop),
          if (blocked) ...[
            const SizedBox(height: 16),
            Text(
              stop.kind == StopKind.dropoff ? t.pickupFirst : t.collectFirst,
              style: ThiyabiText.body,
            ),
          ] else if (!started && !widget.day.onDuty) ...[
            const SizedBox(height: 16),
            Text(t.error_off_duty, style: ThiyabiText.body),
          ],
          if (!blocked && (started || widget.day.onDuty)) ...[
            const SizedBox(height: 16),
            MissingText(started ? t.tapArrived : t.tapLeave),
          ],
          RefusalText(refused),
        ],
      ),
    );
  }
}

/// Calls the customer or the laundry, and counts it: two calls come before "nobody answers".
class CallButton extends ConsumerWidget {
  const CallButton({super.key, required this.stop});

  final DayStop stop;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = L10n.of(context);
    final phone = stop.phone;
    if (phone == null) return const SizedBox.shrink();
    return ThiyabiButton.outline(
      label: stop.atLaundry ? t.callLaundry : t.callCustomer,
      icon: ThiyabiIcons.phone,
      onPressed: () {
        ref.read(dayProvider.notifier).called(stop).ignore();
        ref.read(callProvider)(phone);
      },
    );
  }
}

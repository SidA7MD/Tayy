import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tayy_core/tayy_core.dart';
import 'package:tayy_ui/tayy_ui.dart';

import '../../calls.dart';
import '../../l10n/app_localizations.dart';
import '../../words.dart';
import '../day/day.dart';
import '../day/day_controller.dart';
import 'frame.dart';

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
    final then = widget.day.following(stop);
    return StopFrame(
      stop: stop,
      title: taskOf(t, stop),
      subtitle: [secondOf(t, stop), isolate(stop.orderCode)].join(' · '),
      bottom: [
        TayyButton(
          label: started ? t.arrived : t.setOff,
          large: true,
          onPressed: busy || blocked || (!started && !widget.day.onDuty)
              ? null
              : () => act(stop, started ? 'arrive' : 'start'),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TayyCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  stop.atLaundry ? laundryOf(t, stop.title) : stop.title,
                  style: TayyText.second,
                ),
                Text(stop.line ?? '', style: tayyText(18, FontWeight.w600)),
                if (stop.note case final note?) ...[
                  const SizedBox(height: 8),
                  Text(note, style: tayyText(16, FontWeight.w400)),
                ],
              ],
            ),
          ),
          if (then != null) ...[
            const SizedBox(height: 10),
            TayyPromise(
              title: t.thenTitle,
              line: [
                then.atLaundry ? laundryOf(t, then.title) : then.title,
                ?then.line,
              ].join(' · '),
            ),
          ],
          const SizedBox(height: 16),
          if ((stop.lat, stop.lng) case (final lat?, final lng?))
            TayyButton.outline(
              label: t.openInMaps,
              large: true,
              onPressed: () => ref.read(directionsProvider)(lat, lng),
            ),
          const SizedBox(height: 10),
          CallButton(stop: stop),
          if (blocked) ...[
            const SizedBox(height: 16),
            Text(
              stop.kind == StopKind.dropoff ? t.pickupFirst : t.collectFirst,
              style: TayyText.body,
            ),
          ] else if (!started && !widget.day.onDuty) ...[
            const SizedBox(height: 16),
            Text(t.error_off_duty, style: TayyText.body),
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
    return TayyButton.outline(
      label: stop.atLaundry ? t.callLaundry : t.callCustomer,
      large: true,
      onPressed: () {
        ref.read(dayProvider.notifier).called(stop).ignore();
        ref.read(callProvider)(phone);
      },
    );
  }
}

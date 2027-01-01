import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:thiyabi_ui/thiyabi_ui.dart';

import '../../l10n/app_localizations.dart';
import '../day/day.dart';
import '../day/day_controller.dart';
import '../start/start_gate.dart';
import 'deliver_view.dart';
import 'laundry_views.dart';
import 'pickup_view.dart';
import 'way_view.dart';

/// One stop, on the screen that fits where it is: the way there, then what is done there.
class StopView extends ConsumerStatefulWidget {
  const StopView({super.key, required this.stopId});

  final String stopId;

  @override
  ConsumerState<StopView> createState() => _StopViewState();
}

class _StopViewState extends ConsumerState<StopView> {
  /// The stop as it was when it was last open. Its screen stays until it has sent everything, then leaves by itself.
  DayStop? _open;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final day = ref.watch(dayProvider).day;
    final now = day?.find(widget.stopId);
    if (now != null && now.isOpen && now.hasDetails) _open = now;
    final stop = _open;
    if (day == null || stop == null) {
      return MessageScreen(
        title: t.stopClosedTitle,
        body: t.stopClosedBody,
        label: t.backToRound,
        onPressed: () => context.go('/'),
      );
    }
    if (stop.status != 'arrived') return WayView(day: day, stop: stop);
    return switch (stop.kind) {
      StopKind.pickup => PickupView(stop: stop),
      StopKind.dropoff => DropoffView(day: day, stop: stop),
      StopKind.collect => CollectView(day: day, stop: stop),
      StopKind.delivery => DeliverView(stop: stop),
      // A kind newer than this app.
      _ => MessageScreen(
        title: t.updateTitle,
        body: t.updateBody,
        label: t.backToRound,
        onPressed: () => context.go('/'),
      ),
    };
  }
}

import 'package:thiyabi_core/thiyabi_core.dart';
import 'package:thiyabi_ui/thiyabi_ui.dart';

import '../../l10n/app_localizations.dart';
import '../day/day.dart';

/// The bags of one visit to a laundry, both ways.
class VisitLines extends StatelessWidget {
  const VisitLines({
    super.key,
    required this.leave,
    required this.take,
    required this.notReady,
  });

  final List<DayStop> leave;
  final List<DayStop> take;

  /// Orders that should go back tonight and that the laundry has not finished.
  final List<String> notReady;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    String load(List<DayStop> stops) => [
      t.orderCount(stops.length),
      t.bagCount(stops.fold(0, (sum, stop) => sum + stop.bags)),
    ].join(' · ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (leave.isNotEmpty)
          Text(t.toLeave(load(leave)), style: thiyabiText(15, FontWeight.w600)),
        if (take.isNotEmpty)
          Text(t.toTake(load(take)), style: thiyabiText(15, FontWeight.w600)),
        if (notReady.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            t.notReady(notReady.map(isolate).join(' · ')),
            style: thiyabiText(13, FontWeight.w600, color: ThiyabiColors.error),
          ),
        ],
      ],
    );
  }
}

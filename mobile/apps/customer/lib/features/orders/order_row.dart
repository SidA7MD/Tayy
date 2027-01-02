import 'package:go_router/go_router.dart';
import 'package:thiyabi_api/thiyabi_api.dart';
import 'package:thiyabi_core/thiyabi_core.dart';
import 'package:thiyabi_ui/thiyabi_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../words.dart';

/// An order in a list: what was sent, when, how much, and where it is. An open one has the navy border.
class OrderRow extends StatelessWidget {
  const OrderRow({super.key, required this.order, required this.now});

  final OrderSummary order;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final status = order.status;
    final open =
        status != OrderSummaryStatusEnum.delivered &&
        status != OrderSummaryStatusEnum.cancelled;
    final (label, tone) = statusOf(t, status.value);
    return ThiyabiRow(
      icon: ThiyabiIcons.bag,
      tone: tone,
      title: loadOf(t, order.bags, order.pieces),
      second: [
        isolate(order.code),
        if (order.total case final total?) formatMoney(total, localeOf(t)),
        if (order.arrival case final arrival? when open)
          arrivalOf(t, arrival)
        else if (open)
          beforeOf(t, order.returnBy, now)
        else
          formatDate(order.placedAt, localeOf(t)),
      ].join(' · '),
      trailing: ThiyabiBadge(label: label, tone: tone),
      selected: open,
      onTap: () => context.push('/orders/${order.id}'),
    );
  }
}

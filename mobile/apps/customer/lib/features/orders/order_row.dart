import 'package:go_router/go_router.dart';
import 'package:tayy_api/tayy_api.dart';
import 'package:tayy_core/tayy_core.dart';
import 'package:tayy_ui/tayy_ui.dart';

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
    return TayyRow(
      icon: Icons.local_mall_outlined,
      tone: tone,
      title: loadOf(t, order.bags, order.pieces),
      second: [
        isolate(order.code),
        if (order.total case final total?) formatMoney(total, localeOf(t)),
        if (open)
          beforeOf(t, order.returnBy, now)
        else
          formatDate(order.placedAt, localeOf(t)),
      ].join(' · '),
      trailing: TayyBadge(label: label, tone: tone),
      selected: open,
      onTap: () => context.push('/orders/${order.id}'),
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thiyabi_api/session/session.dart';
import 'package:thiyabi_api/thiyabi_api.dart';
import 'package:thiyabi_core/thiyabi_core.dart';
import 'package:thiyabi_ui/thiyabi_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../words.dart';
import '../start/start_views.dart';
import 'order_row.dart';
import 'orders_controller.dart';

/// Screen 13, سجل الطلبات: the open ones first, then month by month.
class OrdersView extends ConsumerStatefulWidget {
  const OrdersView({super.key});

  @override
  ConsumerState<OrdersView> createState() => _OrdersViewState();
}

class _OrdersViewState extends ConsumerState<OrdersView> {
  String? _error;

  Future<void> _more() async {
    final error = await ref.read(ordersProvider.notifier).more();
    if (mounted) setState(() => _error = error);
  }

  /// The title over each group, in the order the API sent.
  Map<String, List<OrderSummary>> _groups(L10n t, List<OrderSummary> orders) {
    final groups = <String, List<OrderSummary>>{};
    bool open(OrderSummary o) =>
        o.status != OrderSummaryStatusEnum.delivered &&
        o.status != OrderSummaryStatusEnum.cancelled;
    for (final order in orders.where(open)) {
      groups.putIfAbsent(t.ongoing, () => []).add(order);
    }
    for (final order in orders.where((o) => !open(o))) {
      final month = sentence(formatMonth(order.placedAt, localeOf(t)));
      groups.putIfAbsent(month, () => []).add(order);
    }
    return groups;
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final now = ref.watch(clockProvider)();
    return switch (ref.watch(ordersProvider)) {
      AsyncValue(value: final list?) => ThiyabiScreen(
        header: ThiyabiHeader(title: t.tabOrders, subtitle: t.ordersSubtitle),
        onRefresh: () => ref.refresh(ordersProvider.future),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (list.items.isEmpty)
              Text(
                t.ordersEmpty,
                style: ThiyabiText.body,
                textAlign: TextAlign.center,
              ),
            for (final MapEntry(:key, :value) in _groups(
              t,
              list.items,
            ).entries) ...[
              Text(key, style: ThiyabiText.second),
              const SizedBox(height: 8),
              for (final order in value) ...[
                OrderRow(order: order, now: now),
                const SizedBox(height: 10),
              ],
              const SizedBox(height: 10),
            ],
            if (_error case final code?)
              Text(
                refusal(t, code),
                style: thiyabiText(
                  14,
                  FontWeight.w400,
                  color: ThiyabiColors.error,
                ),
              ),
            if (list.next != null)
              ThiyabiButton.outline(label: t.showMore, onPressed: _more),
          ],
        ),
      ),
      AsyncError(:final error) => MessageScreen(
        title: t.errorTitle,
        body: refusal(t, ApiProblem.from(error).code),
        action: (
          label: t.retry,
          onPressed: () => ref.invalidate(ordersProvider),
        ),
      ),
      _ => const Scaffold(body: Center(child: CircularProgressIndicator())),
    };
  }
}

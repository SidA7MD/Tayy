import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:thiyabi_api/session/session.dart';
import 'package:thiyabi_api/thiyabi_api.dart';
import 'package:thiyabi_core/thiyabi_core.dart';
import 'package:thiyabi_ui/thiyabi_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../words.dart';
import '../account/help_row.dart';
import '../start/start_views.dart';
import 'order_controller.dart';
import 'price_lines.dart';

/// Screens 11 and 14: the code for the driver, the stages, the price, and cancelling while the API allows it.
class OrderView extends ConsumerStatefulWidget {
  const OrderView({super.key, required this.orderId});

  final String orderId;

  @override
  ConsumerState<OrderView> createState() => _OrderViewState();
}

class _OrderViewState extends ConsumerState<OrderView> {
  bool _busy = false;
  String? _error;

  Future<void> _cancel(CustomerOrder order) async {
    final reason = await showDialog<String>(
      context: context,
      builder: (context) => _CancelDialog(code: order.code),
    );
    if (reason == null || !mounted) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final error = await ref
        .read(orderProvider(widget.orderId).notifier)
        .cancel(reason);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = error;
    });
  }

  Widget _header(L10n t, CustomerOrder order, DateTime now) {
    final delivered = order.deliveredAt;
    final cancelled = order.status == CustomerOrderStatusEnum.cancelled;
    final waiting = order.pickupCode != null;
    return ThiyabiHeader(
      back: (
        label: isolate(order.code),
        onPressed: () => context.canPop() ? context.pop() : context.go('/'),
      ),
      title: headlineOf(t, order.status.value, onHold: order.onHold),
      highlight: delivered == null && !cancelled,
      subtitle: delivered != null
          ? sentence(t.atHour(dayOf(t, delivered, now), hourOf(t, delivered)))
          : cancelled
          ? null
          : waiting
          ? windowOf(t, order.pickup, now)
          : t.comingBack(beforeOf(t, order.returnBy, now)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final now = ref.watch(clockProvider)();
    final provider = orderProvider(widget.orderId);
    return switch (ref.watch(provider)) {
      AsyncValue(value: final order?) => ThiyabiFresh(
        onRefresh: () {
          if (!_busy) ref.invalidate(provider);
        },
        child: ThiyabiScreen(
          header: _header(t, order, now),
          onRefresh: () => ref.refresh(provider.future),
          bottom: order.actions.contains('cancel')
              ? ThiyabiButton.outline(
                  label: t.cancelOrder,
                  onPressed: _busy ? null : () => _cancel(order),
                )
              : order.actions.contains('pay_bankily')
              ? ThiyabiButton(
                  label: t.payWithBankily,
                  onPressed: () => context.push('/orders/${order.id}/pay'),
                )
              : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_error case final code?) ...[
                Text(
                  refusal(t, code),
                  style: thiyabiText(
                    14,
                    FontWeight.w400,
                    color: ThiyabiColors.error,
                  ),
                ),
                const SizedBox(height: 16),
              ],
              if (order.pickupCode case final code?) ...[
                _PickupCode(code: code),
                const SizedBox(height: 16),
              ],
              if (order.pickupCode == null &&
                  order.status != CustomerOrderStatusEnum.delivered &&
                  order.status != CustomerOrderStatusEnum.cancelled) ...[
                _Stages(steps: order.timeline, now: now),
                const SizedBox(height: 24),
              ],
              _PriceCard(order: order),
              const SizedBox(height: 10),
              if (_paymentOf(t, order) case (final text, final tone)?) ...[
                ThiyabiRow(icon: ThiyabiIcons.cash, tone: tone, title: text),
                const SizedBox(height: 10),
              ],
              if (order.actions.contains('change_slot')) ...[
                ThiyabiRow(
                  icon: ThiyabiIcons.clock,
                  tone: BadgeTone.amber,
                  title: windowOf(t, order.pickup, now),
                  second: t.pickupWord,
                  trailing: Text(t.change, style: ThiyabiText.second),
                  onTap: () => context.push('/orders/${order.id}/slot'),
                ),
                const SizedBox(height: 10),
              ],
              ThiyabiRow(
                trailing: order.actions.contains('change_address')
                    ? Text(t.change, style: ThiyabiText.second)
                    : null,
                onTap: order.actions.contains('change_address')
                    ? () => context.push('/orders/${order.id}/address')
                    : null,
                icon: ThiyabiIcons.mapPin,
                tone: BadgeTone.orange,
                title: order.address.label,
                second: [
                  order.address.line,
                  ?order.address.driverNote,
                ].join(' · '),
              ),
              const SizedBox(height: 10),
              HelpRow(code: order.code),
            ],
          ),
        ),
      ),
      AsyncError(:final error) => MessageScreen(
        title: t.errorTitle,
        body: refusal(t, ApiProblem.from(error).code),
        action: (label: t.retry, onPressed: () => ref.invalidate(provider)),
      ),
      _ => const Scaffold(body: Center(child: CircularProgressIndicator())),
    };
  }
}

/// What became of the money, once something has. Before that, the price says enough.
(String, BadgeTone)? _paymentOf(L10n t, CustomerOrder order) =>
    switch (order.paymentStatus) {
      CustomerOrderPaymentStatusEnum.paid => (t.payment_paid, BadgeTone.green),
      CustomerOrderPaymentStatusEnum.pending => (
        t.payment_pending,
        BadgeTone.amber,
      ),
      CustomerOrderPaymentStatusEnum.refunded => (
        t.payment_refunded,
        BadgeTone.blue,
      ),
      CustomerOrderPaymentStatusEnum.partRefunded => (
        t.payment_part_refunded,
        BadgeTone.blue,
      ),
      _ => null,
    };

/// Large enough to read aloud to the driver.
class _PickupCode extends StatelessWidget {
  const _PickupCode({required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 20,
            vertical: 16,
          ),
          decoration: const BoxDecoration(
            color: ThiyabiColors.navy,
            borderRadius: ThiyabiRadius.card,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  t.pickupCode,
                  style: thiyabiText(14, FontWeight.w400, color: Colors.white),
                ),
              ),
              Text(
                code,
                textDirection: TextDirection.ltr,
                style: thiyabiText(
                  30,
                  FontWeight.w700,
                  color: ThiyabiColors.amber,
                ).copyWith(letterSpacing: 6),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(t.pickupCodeHint, style: ThiyabiText.second),
      ],
    );
  }
}

/// Screen 11, مراحل الغسيل: the timeline, as the API sends it.
class _Stages extends StatelessWidget {
  const _Stages({required this.steps, required this.now});

  final List<TimelineStep> steps;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    String word(TimelineStepStepEnum step) => switch (step) {
      TimelineStepStepEnum.pickedUp => t.step_picked_up,
      TimelineStepStepEnum.counted => t.step_counted,
      TimelineStepStepEnum.washing => t.step_washing,
      TimelineStepStepEnum.ready => t.step_ready,
      TimelineStepStepEnum.delivered => t.step_delivered,
      TimelineStepStepEnum.unknownDefaultOpenApi => t.status_unknown,
    };
    String? when(TimelineStep step) {
      if (step.at case final at?) {
        return sentence(t.atHour(dayOf(t, at, now), hourOf(t, at)));
      }
      if (step.expectedBy case final by?) return sentence(beforeOf(t, by, now));
      return null;
    }

    return Column(
      children: [
        for (final (i, step) in steps.indexed)
          ThiyabiStage(
            label: word(step.step),
            second: when(step),
            state: switch (step.state) {
              TimelineStepStateEnum.done => StageState.done,
              TimelineStepStateEnum.current => StageState.current,
              _ => StageState.next,
            },
            last: i == steps.length - 1,
          ),
      ],
    );
  }
}

/// What was sent and what it costs, line by line, as the API calculated it.
class _PriceCard extends StatelessWidget {
  const _PriceCard({required this.order});

  final CustomerOrder order;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final price = order.price;
    return ThiyabiCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(loadOf(t, order.bags, price?.pieces), style: ThiyabiText.name),
          const SizedBox(height: 8),
          if (price == null)
            Text(t.priceAfterCount, style: ThiyabiText.second)
          else
            PriceLines(
              price: price,
              totalLabel: price.kind == PriceKindEnum.final_
                  ? t.priceFinal
                  : t.priceEstimate,
            ),
        ],
      ),
    );
  }
}

/// Choosing a reason cancels; the last button changes nothing.
class _CancelDialog extends StatelessWidget {
  const _CancelDialog({required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final reasons = {
      'changed_mind': t.cancel_changed_mind,
      'wrong_time': t.cancel_wrong_time,
      'wrong_address': t.cancel_wrong_address,
      'other': t.cancel_other,
    };
    return SimpleDialog(
      backgroundColor: ThiyabiColors.card,
      title: Text(t.cancelTitle(isolate(code)), style: ThiyabiText.name),
      children: [
        for (final MapEntry(:key, :value) in reasons.entries)
          SimpleDialogOption(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            onPressed: () => Navigator.of(context).pop(key),
            child: Text(value, style: ThiyabiText.body),
          ),
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(24, 12, 24, 8),
          child: ThiyabiButton(
            label: t.keepOrder,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
      ],
    );
  }
}

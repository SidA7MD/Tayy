import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tayy_api/session/session.dart';
import 'package:tayy_api/tayy_api.dart';
import 'package:tayy_core/tayy_core.dart';
import 'package:tayy_ui/tayy_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../words.dart';
import '../start/start_views.dart';
import 'order_controller.dart';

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

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final provider = orderProvider(widget.orderId);
    return switch (ref.watch(provider)) {
      AsyncValue(value: final order?) => Scaffold(
        appBar: AppBar(
          backgroundColor: TayyColors.page,
          elevation: 0,
          title: Text(isolate(order.code), style: TayyText.title),
        ),
        body: SafeArea(
          child: RefreshIndicator(
            onRefresh: () => ref.refresh(provider.future),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsetsDirectional.fromSTEB(24, 8, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Summary(order: order),
                  if (order.pickupCode case final code?) ...[
                    const SizedBox(height: 16),
                    _PickupCode(code: code),
                  ],
                  if (order.status != CustomerOrderStatusEnum.cancelled) ...[
                    const SizedBox(height: 16),
                    _Stages(steps: order.timeline),
                  ],
                  const SizedBox(height: 16),
                  _PriceCard(price: order.price),
                  const SizedBox(height: 16),
                  _AddressCard(address: order.address),
                  if (_error case final code?) ...[
                    const SizedBox(height: 16),
                    Text(
                      refusal(t, code),
                      style: tayyText(
                        14,
                        FontWeight.w400,
                        color: TayyColors.error,
                      ),
                    ),
                  ],
                  if (order.actions.contains('cancel')) ...[
                    const SizedBox(height: 24),
                    TayyButton.outline(
                      label: t.cancelOrder,
                      onPressed: _busy ? null : () => _cancel(order),
                    ),
                  ],
                ],
              ),
            ),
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

class _Summary extends StatelessWidget {
  const _Summary({required this.order});

  final CustomerOrder order;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final (label, tone) = statusOf(t, order.status.value, onHold: order.onHold);
    return TayyCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TayyBadge(label: label, tone: tone),
          const SizedBox(height: 12),
          Text(t.pickup, style: TayyText.second),
          Text(windowOf(t, order.pickup), style: TayyText.name),
          const SizedBox(height: 8),
          Text(t.bagCount(order.bags), style: TayyText.body),
          Text(
            t.returnBefore(
              formatTime(order.returnBy, localeOf(t)),
              formatDay(order.returnBy, localeOf(t)),
            ),
            style: TayyText.second,
          ),
        ],
      ),
    );
  }
}

/// Large enough to read aloud to the driver.
class _PickupCode extends StatelessWidget {
  const _PickupCode({required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    return Container(
      padding: const EdgeInsetsDirectional.all(20),
      decoration: const BoxDecoration(
        color: TayyColors.navy,
        borderRadius: TayyRadius.card,
      ),
      child: Column(
        children: [
          Text(
            t.pickupCode,
            style: tayyText(14, FontWeight.w600, color: TayyColors.card),
          ),
          Text(
            isolate(code),
            style: tayyText(40, FontWeight.w700, color: TayyColors.amber),
          ),
          Text(
            t.pickupCodeHint,
            textAlign: TextAlign.center,
            style: tayyText(13, FontWeight.w400, color: TayyColors.line),
          ),
        ],
      ),
    );
  }
}

/// The timeline, as the API sends it.
class _Stages extends StatelessWidget {
  const _Stages({required this.steps});

  final List<TimelineStep> steps;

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
    return TayyCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.stages, style: TayyText.name),
          const SizedBox(height: 12),
          for (final step in steps)
            Padding(
              padding: const EdgeInsetsDirectional.symmetric(vertical: 6),
              child: Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: switch (step.state) {
                        TimelineStepStateEnum.done => TayyColors.navy,
                        TimelineStepStateEnum.current => TayyColors.amber,
                        _ => TayyColors.line,
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      word(step.step),
                      style: step.state == TimelineStepStateEnum.current
                          ? TayyText.name
                          : TayyText.body,
                    ),
                  ),
                  if (step.at case final at?)
                    Text(formatTime(at, localeOf(t)), style: TayyText.second),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _PriceCard extends StatelessWidget {
  const _PriceCard({required this.price});

  final Price? price;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final locale = localeOf(t);
    final price = this.price;
    if (price == null) {
      return TayyCard(child: Text(t.priceAfterCount, style: TayyText.body));
    }
    Widget line(String label, int amount, {bool strong = false}) => Padding(
      padding: const EdgeInsetsDirectional.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: strong ? TayyText.name : TayyText.body),
          ),
          Text(
            formatMoney(amount, locale),
            style: strong ? TayyText.title : TayyText.body,
          ),
        ],
      ),
    );
    return TayyCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            price.kind == PriceKindEnum.final_ ? t.priceFinal : t.priceEstimate,
            style: TayyText.name,
          ),
          const SizedBox(height: 8),
          for (final item in price.lines)
            line(
              '${isolate('${item.quantity} ×')} ${nameOf(t, item.category)}',
              item.amount,
            ),
          if (price.deliveryFee > 0) line(t.deliveryFee, price.deliveryFee),
          const Divider(),
          line(t.total, price.total, strong: true),
        ],
      ),
    );
  }
}

class _AddressCard extends StatelessWidget {
  const _AddressCard({required this.address});

  final Address address;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    return TayyCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.address, style: TayyText.second),
          Text(address.label, style: TayyText.name),
          Text(address.line, style: TayyText.body),
          if (address.driverNote case final note?)
            Text(note, style: TayyText.second),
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
      backgroundColor: TayyColors.card,
      title: Text(t.cancelTitle(isolate(code)), style: TayyText.name),
      children: [
        for (final MapEntry(:key, :value) in reasons.entries)
          SimpleDialogOption(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            onPressed: () => Navigator.of(context).pop(key),
            child: Text(value, style: TayyText.body),
          ),
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(24, 12, 24, 8),
          child: TayyButton(
            label: t.keepOrder,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
      ],
    );
  }
}

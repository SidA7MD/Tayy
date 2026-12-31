import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tayy_api/session/session.dart';
import 'package:tayy_api/tayy_api.dart';
import 'package:tayy_core/tayy_core.dart';
import 'package:tayy_ui/tayy_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../providers.dart';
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

  Widget _header(L10n t, CustomerOrder order, DateTime now) {
    final delivered = order.deliveredAt;
    final cancelled = order.status == CustomerOrderStatusEnum.cancelled;
    final waiting = order.pickupCode != null;
    return TayyHeader(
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
      AsyncValue(value: final order?) => TayyScreen(
        header: _header(t, order, now),
        onRefresh: () => ref.refresh(provider.future),
        bottom: order.actions.contains('cancel')
            ? TayyButton.outline(
                label: t.cancelOrder,
                onPressed: _busy ? null : () => _cancel(order),
              )
            : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_error case final code?) ...[
              Text(
                refusal(t, code),
                style: tayyText(14, FontWeight.w400, color: TayyColors.error),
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
            TayyRow(
              icon: Icons.location_on_outlined,
              tone: BadgeTone.orange,
              title: order.address.label,
              second: [
                order.address.line,
                ?order.address.driverNote,
              ].join(' · '),
            ),
          ],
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
            color: TayyColors.navy,
            borderRadius: TayyRadius.card,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  t.pickupCode,
                  style: tayyText(14, FontWeight.w400, color: Colors.white),
                ),
              ),
              Text(
                code,
                textDirection: TextDirection.ltr,
                style: tayyText(
                  30,
                  FontWeight.w700,
                  color: TayyColors.amber,
                ).copyWith(letterSpacing: 6),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(t.pickupCodeHint, style: TayyText.second),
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
          TayyStage(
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
    final locale = localeOf(t);
    final price = order.price;
    Widget line(String label, int amount, {bool strong = false}) => Padding(
      padding: const EdgeInsetsDirectional.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: strong ? TayyText.name : TayyText.body),
          ),
          Text(
            formatMoney(amount, locale),
            style: strong ? tayyText(18, FontWeight.w700) : TayyText.body,
          ),
        ],
      ),
    );
    return TayyCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(loadOf(t, order.bags, price?.pieces), style: TayyText.name),
          const SizedBox(height: 8),
          if (price == null)
            Text(t.priceAfterCount, style: TayyText.second)
          else ...[
            for (final item in price.lines)
              line(
                '${nameOf(t, item.category)} ${isolate('× ${item.quantity}')}',
                item.amount,
              ),
            if (price.deliveryFee > 0) line(t.deliveryFee, price.deliveryFee),
            const Divider(),
            line(
              price.kind == PriceKindEnum.final_
                  ? t.priceFinal
                  : t.priceEstimate,
              price.total,
              strong: true,
            ),
          ],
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

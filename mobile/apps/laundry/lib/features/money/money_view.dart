import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:thiyabi_api/session/session.dart';
import 'package:thiyabi_api/thiyabi_api.dart';
import 'package:thiyabi_core/thiyabi_core.dart';
import 'package:thiyabi_ui/thiyabi_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../words.dart';
import '../jobs/jobs_controller.dart';
import '../start/start_gate.dart';
import 'history_view.dart';
import 'money_controller.dart';

/// Screen 4, مستحقاتي: the money that waits, day by day, then what was paid.
class MoneyView extends ConsumerStatefulWidget {
  const MoneyView({super.key});

  @override
  ConsumerState<MoneyView> createState() => _MoneyViewState();
}

class _MoneyViewState extends ConsumerState<MoneyView> {
  String? _error;

  Future<void> _more() async {
    final error = await ref.read(moneyProvider.notifier).more();
    if (mounted) setState(() => _error = error);
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final state = ref.watch(moneyProvider);
    final now = ref.read(clockProvider)().toUtc();
    final thisMonth = historyProvider((month: monthKey(now), search: ''));
    final month = ref.watch(thisMonth).value;
    final washing = (ref.watch(jobsProvider).jobs ?? [])
        .where((job) => job.state == LaundryJobStateEnum.washing)
        .fold(0, (sum, job) => sum + (job.amount ?? 0));
    return switch (state) {
      AsyncValue(value: final money?) => ThiyabiScreen(
        header: ThiyabiHeader(title: t.tabMoney, subtitle: t.moneySubtitle),
        onRefresh: () {
          ref.invalidate(historyProvider);
          return ref.refresh(moneyProvider.future);
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (state.hasError) ...[
              Text(
                refusalOf(t, state.error!),
                style: thiyabiText(
                  14,
                  FontWeight.w400,
                  color: ThiyabiColors.error,
                ),
              ),
              const SizedBox(height: 10),
            ],
            ThiyabiAmount(
              label: t.moneyWaiting,
              amount: formatMoney(money.earnings.total, localeOf(t)),
              line: t.nextPayout(
                formatDay(dayOf(money.earnings.nextPayoutOn), localeOf(t)),
              ),
              foot: [
                if (month != null)
                  (
                    value: formatMoney(month.amount, localeOf(t)),
                    label: t.monthEarned,
                  ),
                (value: formatMoney(washing, localeOf(t)), label: t.washingNow),
              ],
            ),
            const SizedBox(height: 22),
            if (month != null && month.items.isNotEmpty) ...[
              _Title(t.lastJobs),
              for (final item in month.items.take(3)) ...[
                HistoryRow(item: item),
                const SizedBox(height: 10),
              ],
            ],
            ThiyabiRow(
              icon: ThiyabiIcons.orders,
              tone: BadgeTone.blue,
              title: t.historyTitle,
              second: t.historyHint,
              trailing: const Icon(ThiyabiIcons.chevronRight, size: 18),
              onTap: () => context.push('/history'),
            ),
            const SizedBox(height: 22),
            _Title(t.sinceLastPayout),
            if (money.earnings.days.isEmpty)
              Text(t.nothingWaiting, style: ThiyabiText.second)
            else
              ThiyabiCard(
                child: Column(
                  children: [
                    for (final (i, day) in money.earnings.days.indexed) ...[
                      if (i > 0)
                        const Divider(height: 22, color: ThiyabiColors.line),
                      _Day(day: day),
                    ],
                  ],
                ),
              ),
            const SizedBox(height: 22),
            _Title(t.payouts),
            if (money.payouts.isEmpty)
              Text(t.noPayouts, style: ThiyabiText.second),
            for (final payout in money.payouts) ...[
              PayoutCard(
                payout: payout,
                onTap: () => context.push('/payouts/${payout.id}'),
              ),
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
            if (money.next != null)
              ThiyabiButton.outline(label: t.showMore, onPressed: _more),
          ],
        ),
      ),
      AsyncError(:final error) => failed(t, error, () {
        ref.invalidate(moneyProvider);
      }),
      _ => const Scaffold(body: Center(child: CircularProgressIndicator())),
    };
  }
}

/// The page when its first answer is an error.
Widget failed(L10n t, Object error, VoidCallback retry) {
  final code = ApiProblem.from(error).code;
  return MessageScreen(
    title: code == 'offline' ? t.offlineTitle : t.errorTitle,
    body: refusal(t, code),
    label: t.retry,
    onPressed: retry,
  );
}

class _Title extends StatelessWidget {
  const _Title(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(start: 2, bottom: 8),
    child: Text(text, style: thiyabiText(14, FontWeight.w600)),
  );
}

class _Day extends StatelessWidget {
  const _Day({required this.day});

  final EarningsDay day;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                sentence(formatDay(dayOf(day.day), localeOf(t))),
                style: thiyabiText(15, FontWeight.w600),
              ),
              Text(
                '${t.orderCount(day.orders)} · ${t.pieceCount(day.pieces)}',
                style: ThiyabiText.second,
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Text(
          formatMoney(day.amount, localeOf(t)),
          style: thiyabiText(15, FontWeight.w700),
        ),
      ],
    );
  }
}

/// One payout: how much, until when, and whether the money was sent.
class PayoutCard extends StatelessWidget {
  const PayoutCard({super.key, required this.payout, this.onTap});

  final Payout payout;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final paid = payout.status == PayoutStatusEnum.paid;
    final until = formatDate(lastDayOf(payout.cutoffAt), localeOf(t));
    return ThiyabiRow(
      icon: paid ? ThiyabiIcons.check : ThiyabiIcons.clock,
      tone: paid ? BadgeTone.green : BadgeTone.amber,
      title: formatMoney(payout.amount, localeOf(t)),
      second: [
        '${t.orderCount(payout.orders)} · ${t.untilDay(until)}',
        if (payout.reference case final reference?)
          t.referenceOf(isolate(reference)),
      ].join('\n'),
      trailing: ThiyabiBadge(
        label: paid ? t.payoutPaid : t.payoutPrepared,
        tone: paid ? BadgeTone.green : BadgeTone.amber,
      ),
      onTap: onTap,
    );
  }
}

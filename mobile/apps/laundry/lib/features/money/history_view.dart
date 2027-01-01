import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:thiyabi_api/thiyabi_api.dart';
import 'package:thiyabi_core/thiyabi_core.dart';
import 'package:thiyabi_ui/thiyabi_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../words.dart';
import 'money_controller.dart';
import 'money_view.dart';

/// Every job the laundry has finished, month by month, or the one whose number is typed.
class HistoryView extends ConsumerStatefulWidget {
  const HistoryView({super.key});

  @override
  ConsumerState<HistoryView> createState() => _HistoryViewState();
}

class _HistoryViewState extends ConsumerState<HistoryView> {
  final _typed = TextEditingController();
  late DateTime _month;
  String _search = '';
  Timer? _wait;
  String? _error;

  DateTime get _thisMonth {
    final now = ref.read(clockProvider)().toUtc();
    return DateTime.utc(now.year, now.month);
  }

  @override
  void initState() {
    super.initState();
    _month = _thisMonth;
  }

  @override
  void dispose() {
    _wait?.cancel();
    _typed.dispose();
    super.dispose();
  }

  void _go(int months) => setState(() {
    _month = DateTime.utc(_month.year, _month.month + months);
    _error = null;
  });

  /// Asks once the fingers stop, with the digits only: "TY-2481" and "2481" are the same order.
  void _look(String text) {
    _wait?.cancel();
    _wait = Timer(const Duration(milliseconds: 400), () {
      final digits = text.replaceAll(RegExp(r'\D'), '');
      if (mounted && digits != _search) {
        setState(() {
          _search = digits;
          _error = null;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final provider = historyProvider((
      month: monthKey(_month),
      search: _search,
    ));
    final history = ref.watch(provider);
    return ThiyabiScreen(
      header: ThiyabiHeader(
        title: t.historyTitle,
        back: (label: t.tabMoney, onPressed: () => leave(context)),
      ),
      onRefresh: () => ref.refresh(provider.future),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ThiyabiField(
            label: t.findOrder,
            controller: _typed,
            keyboardType: TextInputType.number,
            ltr: true,
            prefix: 'TY-',
            maxLength: 12,
            onChanged: _look,
          ),
          const SizedBox(height: 12),
          if (_search.isEmpty) ...[
            ThiyabiMonth(
              label: sentence(formatMonthYear(_month, localeOf(t))),
              previous: t.monthBefore,
              next: t.monthAfter,
              onPrevious: () => _go(-1),
              onNext: _month.isBefore(_thisMonth) ? () => _go(1) : null,
            ),
            const SizedBox(height: 12),
          ],
          switch (history) {
            AsyncValue(value: final found?) => _Found(
              history: found,
              searching: _search.isNotEmpty,
              error: _error,
              onMore: () async {
                final error = await ref.read(provider.notifier).more();
                if (mounted) setState(() => _error = error);
              },
            ),
            AsyncError(:final error) => Padding(
              padding: const EdgeInsetsDirectional.only(top: 24),
              child: Column(
                children: [
                  Text(
                    refusalOf(t, error),
                    style: ThiyabiText.body,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  ThiyabiButton.outline(
                    label: t.retry,
                    onPressed: () => ref.invalidate(provider),
                  ),
                ],
              ),
            ),
            _ => const Padding(
              padding: EdgeInsetsDirectional.only(top: 40),
              child: Center(child: CircularProgressIndicator()),
            ),
          },
        ],
      ),
    );
  }
}

class _Found extends StatelessWidget {
  const _Found({
    required this.history,
    required this.searching,
    required this.error,
    required this.onMore,
  });

  final LaundryHistory history;
  final bool searching;
  final String? error;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    if (history.items.isEmpty) {
      return Padding(
        padding: const EdgeInsetsDirectional.symmetric(vertical: 40),
        child: Text(
          searching ? t.nothingFound : t.nothingThatMonth,
          style: ThiyabiText.body,
          textAlign: TextAlign.center,
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!searching) ...[
          ThiyabiAmount(
            label: t.monthEarned,
            amount: formatMoney(history.amount, localeOf(t)),
            foot: [
              (value: formatNumber(history.orders), label: t.ordersWord),
              (value: formatNumber(history.pieces), label: t.piecesWord),
            ],
          ),
          const SizedBox(height: 16),
        ],
        for (final item in history.items) ...[
          HistoryRow(item: item),
          const SizedBox(height: 10),
        ],
        if (error case final code?)
          Text(
            refusal(t, code),
            style: thiyabiText(14, FontWeight.w400, color: ThiyabiColors.error),
          ),
        if (history.nextCursor != null)
          ThiyabiButton.outline(label: t.showMore, onPressed: onMore),
      ],
    );
  }
}

/// A finished job: its number, its day, what it was worth, and whether that was paid.
class HistoryRow extends StatelessWidget {
  const HistoryRow({super.key, required this.item});

  final LaundryHistoryItem item;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final (word, tone) = switch (item.payment) {
      LaundryHistoryItemPaymentEnum.paid => (t.payoutPaid, BadgeTone.green),
      LaundryHistoryItemPaymentEnum.prepared => (
        t.payoutPrepared,
        BadgeTone.amber,
      ),
      _ => (t.paymentWaiting, BadgeTone.blue),
    };
    return ThiyabiCard(
      onTap: () => context.push('/history/${item.orderId}'),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(isolate(item.code), style: ThiyabiText.name),
                Text(
                  '${formatDate(item.readyAt, localeOf(t))} · ${t.pieceCount(item.pieces)}',
                  style: ThiyabiText.second,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                formatMoney(item.amount, localeOf(t)),
                style: thiyabiText(15, FontWeight.w700),
              ),
              const SizedBox(height: 4),
              ThiyabiBadge(label: word, tone: tone),
            ],
          ),
        ],
      ),
    );
  }
}

/// The orders inside one payout: what the laundry compares with its own notebook.
class PayoutView extends ConsumerWidget {
  const PayoutView({super.key, required this.payoutId});

  final String payoutId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = L10n.of(context);
    final provider = payoutOrdersProvider(payoutId);
    return switch (ref.watch(provider)) {
      AsyncValue(value: final orders?) => ThiyabiScreen(
        header: ThiyabiHeader(
          title: t.payoutTitle,
          back: (label: t.tabMoney, onPressed: () => leave(context)),
        ),
        onRefresh: () => ref.refresh(provider.future),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ThiyabiAmount(
              label:
                  orders.firstOrNull?.payment ==
                      LaundryHistoryItemPaymentEnum.paid
                  ? t.payoutPaid
                  : t.payoutPrepared,
              amount: formatMoney(
                orders.fold(0, (sum, order) => sum + order.amount),
                localeOf(t),
              ),
              line: t.orderCount(orders.length),
            ),
            const SizedBox(height: 16),
            for (final order in orders) ...[
              HistoryRow(item: order),
              const SizedBox(height: 10),
            ],
          ],
        ),
      ),
      AsyncError(:final error) => failed(t, error, () {
        ref.invalidate(provider);
      }),
      _ => const Scaffold(body: Center(child: CircularProgressIndicator())),
    };
  }
}

/// What was counted in a finished job, piece by piece.
class PastJobView extends ConsumerWidget {
  const PastJobView({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = L10n.of(context);
    final provider = pastJobProvider(orderId);
    return switch (ref.watch(provider)) {
      AsyncValue(value: final job?) => ThiyabiScreen(
        header: ThiyabiHeader(
          title: isolate(job.code),
          subtitle: [
            if (job.bagLetters.isNotEmpty) t.bagCount(job.bagLetters.length),
            if (job.separateWhites) t.separateWhites,
            if (job.lightStarch) t.lightStarch,
          ].join(' · '),
          back: (label: t.historyTitle, onPressed: () => leave(context)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ThiyabiAmount(
              label: t.jobAmount,
              amount: formatMoney(job.amount ?? 0, localeOf(t)),
              line: t.pieceCount(job.pieces ?? 0),
            ),
            const SizedBox(height: 16),
            ThiyabiCard(
              child: Column(
                children: [
                  for (final (i, line)
                      in job.categories
                          .where((c) => (c.quantity ?? 0) > 0)
                          .indexed) ...[
                    if (i > 0)
                      const Divider(height: 22, color: ThiyabiColors.line),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            nameOf(t, line.name),
                            style: ThiyabiText.body,
                          ),
                        ),
                        Text(
                          isolate(
                            '${formatNumber(line.quantity!)} × ${formatNumber(line.price)}',
                          ),
                          style: thiyabiText(15, FontWeight.w600),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
      AsyncError(:final error) => failed(t, error, () {
        ref.invalidate(provider);
      }),
      _ => const Scaffold(body: Center(child: CircularProgressIndicator())),
    };
  }
}

void leave(BuildContext context) =>
    context.canPop() ? context.pop() : context.go('/money');

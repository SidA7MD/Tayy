import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:thiyabi_api/session/session.dart';
import 'package:thiyabi_api/thiyabi_api.dart';
import 'package:thiyabi_core/thiyabi_core.dart';
import 'package:thiyabi_ui/thiyabi_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../words.dart';
import '../day/day_controller.dart';
import '../start/start_gate.dart';
import 'cash_controller.dart';

/// Screen 8, النقد معي: the total is the sum of the lines. Once handed over, new cash starts a new list.
class CashView extends ConsumerWidget {
  const CashView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = L10n.of(context);
    final unsent = ref.watch(dayProvider.select((s) => s.unsent));
    return switch (ref.watch(cashProvider)) {
      AsyncValue(value: final cash?) => ThiyabiScreen(
        header: ThiyabiHeader(title: t.tabCash, subtitle: t.cashSubtitle),
        onRefresh: () => ref.refresh(cashProvider.future),
        bottom: cash.balance == 0 || cash.openHandover != null
            ? null
            : ThiyabiButton(
                label: t.handOver,
                icon: ThiyabiIcons.cash,
                // What the office counts must be all of it: first the deliveries that wait for the network.
                onPressed: unsent > 0
                    ? null
                    : () => context.push('/cash/hand-over'),
              ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ThiyabiAmount(
              label: t.cashToHandOver,
              amount: formatMoney(cash.balance, localeOf(t)),
              line: cash.lines.isEmpty
                  ? t.noCash
                  : t.paymentCount(cash.lines.length),
            ),
            if (unsent > 0) ...[
              const SizedBox(height: 10),
              Text(t.sendFirst(unsent), style: ThiyabiText.second),
            ],
            if (cash.openHandover case final open?) ...[
              const SizedBox(height: 12),
              ThiyabiRow(
                icon: ThiyabiIcons.clock,
                tone: BadgeTone.amber,
                title: t.officeCounts,
                second:
                    '${formatMoney(open.declared, localeOf(t))} · ${momentOf(t, open.declaredAt)}',
              ),
              if (cash.balance > 0) ...[
                const SizedBox(height: 8),
                Text(t.nextHandover, style: ThiyabiText.second),
              ],
            ],
            if (cash.lines.isNotEmpty) ...[
              const SizedBox(height: 22),
              _Title(t.cashLines),
              ThiyabiCard(
                child: Column(
                  children: [
                    for (final (i, line) in cash.lines.indexed) ...[
                      if (i > 0)
                        const Divider(height: 22, color: ThiyabiColors.line),
                      _Line(
                        title: line.customer,
                        second:
                            '${isolate(line.orderCode)} · ${momentOf(t, line.at)}',
                        amount: line.amount,
                      ),
                    ],
                  ],
                ),
              ),
            ],
            const SizedBox(height: 22),
            ThiyabiRow(
              icon: ThiyabiIcons.orders,
              tone: BadgeTone.blue,
              title: t.pastHandovers,
              trailing: const Icon(ThiyabiIcons.chevronRight, size: 18),
              onTap: () => context.push('/cash/past'),
            ),
          ],
        ),
      ),
      AsyncError(:final error) => failed(t, error, () {
        ref.invalidate(cashProvider);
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

class _Line extends StatelessWidget {
  const _Line({
    required this.title,
    required this.second,
    required this.amount,
  });

  final String title;
  final String second;
  final int amount;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: thiyabiText(15, FontWeight.w600)),
            Text(second, style: ThiyabiText.second),
          ],
        ),
      ),
      const SizedBox(width: 12),
      Text(
        formatMoney(amount, localeOf(L10n.of(context))),
        style: thiyabiText(15, FontWeight.w700),
      ),
    ],
  );
}

/// He counts first and types what he counted, so a gap is seen before the office sees it.
class HandOverView extends ConsumerStatefulWidget {
  const HandOverView({super.key});

  @override
  ConsumerState<HandOverView> createState() => _HandOverViewState();
}

class _HandOverViewState extends ConsumerState<HandOverView> {
  final _typed = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  int? get _counted => int.tryParse(_typed.text);

  Future<void> _send() async {
    final t = L10n.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    final error = await ref.read(cashProvider.notifier).handOver(_counted!);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = error;
    });
    if (error != null) return;
    leave(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(t.handedOver)));
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final balance = ref.watch(cashProvider).value?.balance ?? 0;
    final counted = _counted;
    final gap = counted == null ? 0 : counted - balance;
    return ThiyabiScreen(
      header: ThiyabiHeader(
        title: t.handOver,
        subtitle: t.handOverBody,
        back: (label: t.tabCash, onPressed: () => leave(context)),
      ),
      bottom: ThiyabiButton(
        label: t.handOverConfirm,
        onPressed: counted == null || _busy ? null : _send,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ThiyabiAmount(
            label: t.cashToHandOver,
            amount: formatMoney(balance, localeOf(t)),
          ),
          const SizedBox(height: 18),
          ThiyabiField(
            label: t.youCounted,
            controller: _typed,
            keyboardType: TextInputType.number,
            ltr: true,
            maxLength: 7,
            autofocus: true,
            onChanged: (_) => setState(() => _error = null),
          ),
          if (gap != 0) ...[
            const SizedBox(height: 10),
            Semantics(
              liveRegion: true,
              child: Text(
                gap < 0
                    ? t.cashMissing(formatMoney(-gap, localeOf(t)))
                    : t.cashExtra(formatMoney(gap, localeOf(t))),
                style: thiyabiText(
                  14,
                  FontWeight.w600,
                  color: ThiyabiColors.error,
                  height: 1.45,
                ),
              ),
            ),
          ],
          if (_error case final code?) ...[
            const SizedBox(height: 10),
            Text(
              refusal(t, code),
              style: thiyabiText(
                14,
                FontWeight.w600,
                color: ThiyabiColors.error,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// What he gave to the office before, and what the office counted.
class PastHandoversView extends ConsumerWidget {
  const PastHandoversView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = L10n.of(context);
    return switch (ref.watch(handoversProvider)) {
      AsyncValue(value: final handovers?) => ThiyabiScreen(
        header: ThiyabiHeader(
          title: t.pastHandovers,
          back: (label: t.tabCash, onPressed: () => leave(context)),
        ),
        onRefresh: () => ref.refresh(handoversProvider.future),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (handovers.isEmpty)
              Padding(
                padding: const EdgeInsetsDirectional.symmetric(vertical: 40),
                child: Text(
                  t.noHandovers,
                  style: ThiyabiText.body,
                  textAlign: TextAlign.center,
                ),
              ),
            for (final handover in handovers) ...[
              _Past(handover: handover),
              const SizedBox(height: 10),
            ],
          ],
        ),
      ),
      AsyncError(:final error) => failed(t, error, () {
        ref.invalidate(handoversProvider);
      }),
      _ => const Scaffold(body: Center(child: CircularProgressIndicator())),
    };
  }
}

class _Past extends StatelessWidget {
  const _Past({required this.handover});

  final Handover handover;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final gap = handover.difference;
    final (word, tone) = switch (gap) {
      null => (t.waitingOffice, BadgeTone.amber),
      0 => (t.exact, BadgeTone.green),
      < 0 => (t.short, BadgeTone.red),
      _ => (t.over, BadgeTone.blue),
    };
    return ThiyabiRow(
      icon: gap == null ? ThiyabiIcons.clock : ThiyabiIcons.cash,
      tone: tone,
      title: formatMoney(handover.counted ?? handover.declared, localeOf(t)),
      second: [
        momentOf(t, handover.declaredAt),
        if (gap != null && gap < 0)
          t.wasMissing(formatMoney(-gap, localeOf(t))),
        if (gap != null && gap > 0) t.wasExtra(formatMoney(gap, localeOf(t))),
      ].join('\n'),
      trailing: ThiyabiBadge(label: word, tone: tone),
    );
  }
}

void leave(BuildContext context) =>
    context.canPop() ? context.pop() : context.go('/');

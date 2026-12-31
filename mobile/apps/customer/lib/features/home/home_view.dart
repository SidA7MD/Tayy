import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tayy_api/session/session.dart';
import 'package:tayy_api/tayy_api.dart';
import 'package:tayy_core/tayy_core.dart';
import 'package:tayy_ui/tayy_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../words.dart';
import '../start/start_views.dart';
import 'home_controller.dart';

/// Screen 4, الرئيسية: open orders first, then the next window and the prices.
class HomeView extends ConsumerWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = L10n.of(context);
    return switch (ref.watch(homeProvider)) {
      // What is already on screen stays there while it is read again.
      AsyncValue(value: final home?) => Scaffold(
        backgroundColor: TayyColors.navy,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _Header(firstName: home.firstName),
              Expanded(
                child: ClipRRect(
                  borderRadius: TayyRadius.sheet,
                  child: ColoredBox(
                    color: TayyColors.page,
                    child: RefreshIndicator(
                      onRefresh: () => ref.refresh(homeProvider.future),
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsetsDirectional.all(24),
                        child: _Content(home: home),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      AsyncError(:final error) => MessageScreen(
        title: t.errorTitle,
        body: ApiProblem.from(error).offline ? t.offlineBody : t.errorBody,
        action: (label: t.retry, onPressed: () => ref.invalidate(homeProvider)),
      ),
      _ => const Scaffold(body: Center(child: CircularProgressIndicator())),
    };
  }
}

class _Header extends ConsumerWidget {
  const _Header({required this.firstName});

  final String firstName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = L10n.of(context);
    // Nouakchott is UTC+0 all year.
    final morning = ref.watch(clockProvider)().toUtc().hour < 12;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(24, 16, 12, 20),
      child: Row(
        children: [
          Expanded(
            child: Text(
              morning ? t.goodMorning(firstName) : t.goodEvening(firstName),
              style: tayyText(20, FontWeight.w600, color: TayyColors.card),
            ),
          ),
          TextButton(
            onPressed: () => context.push('/account'),
            child: Text(
              t.account,
              style: tayyText(15, FontWeight.w600, color: TayyColors.amber),
            ),
          ),
        ],
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.home});

  final Home home;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (home.activeOrders.isNotEmpty) ...[
          Text(t.yourOrders, style: TayyText.name),
          const SizedBox(height: 12),
          for (final order in home.activeOrders) ...[
            _OrderCard(order: order),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 12),
        ],
        Text(t.nextWindow, style: TayyText.name),
        const SizedBox(height: 12),
        TayyCard(
          child: Text(
            home.nextSlot == null ? t.noWindow : windowOf(t, home.nextSlot!),
            style: TayyText.body,
          ),
        ),
        const SizedBox(height: 24),
        Text(t.prices, style: TayyText.name),
        const SizedBox(height: 12),
        TayyCard(
          child: Column(
            children: [
              for (final category in home.categories)
                Padding(
                  padding: const EdgeInsetsDirectional.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          nameOf(t, category.name),
                          style: TayyText.body,
                        ),
                      ),
                      Text(
                        formatMoney(category.price, localeOf(t)),
                        style: TayyText.name,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});

  final OrderSummary order;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final (label, tone) = statusOf(t, order.status.value);
    return TayyCard(
      onTap: () => context.push('/orders/${order.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(isolate(order.code), style: TayyText.name)),
              TayyBadge(label: label, tone: tone),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            [
              t.bagCount(order.bags),
              if (order.total != null) formatMoney(order.total!, localeOf(t)),
            ].join(' · '),
            style: TayyText.body,
          ),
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

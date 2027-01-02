import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:thiyabi_api/session/session.dart';
import 'package:thiyabi_api/thiyabi_api.dart';
import 'package:thiyabi_core/thiyabi_core.dart';
import 'package:thiyabi_ui/thiyabi_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../words.dart';
import '../orders/order_row.dart';
import '../start/start_views.dart';
import 'home_controller.dart';

/// Screen 4, الرئيسية: an open order takes the top place, then the next window and the prices.
class HomeView extends ConsumerWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = L10n.of(context);
    final now = ref.watch(clockProvider)();
    return switch (ref.watch(homeProvider)) {
      // What is already on screen stays there while it is read again.
      AsyncValue(value: final home?) => ThiyabiFresh(
        every: const Duration(minutes: 1),
        onRefresh: () => ref.invalidate(homeProvider),
        child: ThiyabiScreen(
          header: _Header(home: home, now: now),
          onRefresh: () => ref.refresh(homeProvider.future),
          child: _Content(home: home, now: now),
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

class _Header extends StatelessWidget {
  const _Header({required this.home, required this.now});

  final Home home;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final morning = now.toUtc().hour < 12;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (home.defaultAddress case final address?) ...[
          Text(
            t.pickupFrom,
            style: thiyabiText(
              12,
              FontWeight.w400,
              color: ThiyabiColors.onNavy,
            ),
          ),
          const SizedBox(height: 2),
          Row(
            children: [
              const Icon(
                ThiyabiIcons.mapPin,
                size: 16,
                color: ThiyabiColors.amber,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${address.label} · ${nameOf(t, address.zone.name)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: thiyabiText(15, FontWeight.w600, color: Colors.white),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
        ThiyabiHeader(
          title: morning
              ? t.goodMorning(home.firstName)
              : t.goodEvening(home.firstName),
          subtitle: t.homeTagline,
        ),
      ],
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.home, required this.now});

  final Home home;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final order in home.activeOrders) ...[
          OrderRow(order: order, now: now),
          const SizedBox(height: 10),
        ],
        ThiyabiCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(t.nextWindow, style: ThiyabiText.second),
              const SizedBox(height: 4),
              Text(
                home.nextSlot == null
                    ? t.noWindow
                    : windowOf(t, home.nextSlot!, now),
                style: thiyabiText(18, FontWeight.w600),
              ),
              if (home.nextSlot != null) ...[
                const SizedBox(height: 12),
                ThiyabiButton(
                  label: t.book,
                  onPressed: () => context.push('/book'),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(child: Text(t.prices, style: ThiyabiText.name)),
            Text(t.perPiece, style: ThiyabiText.second),
          ],
        ),
        const SizedBox(height: 10),
        for (final category in home.categories) ...[
          ThiyabiRow(
            icon: garmentIcon(category.icon).$1,
            tone: garmentIcon(category.icon).$2,
            title: nameOf(t, category.name),
            trailing: Text(
              formatMoney(category.price, localeOf(t)),
              style: thiyabiText(15, FontWeight.w600),
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

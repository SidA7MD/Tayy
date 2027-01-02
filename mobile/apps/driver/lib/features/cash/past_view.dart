import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thiyabi_api/thiyabi_api.dart';
import 'package:thiyabi_core/thiyabi_core.dart';
import 'package:thiyabi_ui/thiyabi_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../words.dart';
import 'cash_controller.dart';
import 'cash_view.dart';

/// His days, month by month: the missions and the cash, without the people he met.
class PastDaysView extends ConsumerStatefulWidget {
  const PastDaysView({super.key});

  @override
  ConsumerState<PastDaysView> createState() => _PastDaysViewState();
}

class _PastDaysViewState extends ConsumerState<PastDaysView> {
  late DateTime _month;

  DateTime get _thisMonth {
    final now = ref.read(clockProvider)().toUtc();
    return DateTime.utc(now.year, now.month);
  }

  @override
  void initState() {
    super.initState();
    _month = _thisMonth;
  }

  void _go(int months) =>
      setState(() => _month = DateTime.utc(_month.year, _month.month + months));

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final provider = pastProvider(monthKey(_month));
    return ThiyabiScreen(
      header: ThiyabiHeader(
        title: t.myDays,
        back: (label: t.tabProfile, onPressed: () => leave(context)),
      ),
      onRefresh: () => ref.refresh(provider.future),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ThiyabiMonth(
            label: sentence(formatMonthYear(_month, localeOf(t))),
            previous: t.monthBefore,
            next: t.monthAfter,
            onPrevious: () => _go(-1),
            onNext: _month.isBefore(_thisMonth) ? () => _go(1) : null,
          ),
          const SizedBox(height: 12),
          switch (ref.watch(provider)) {
            AsyncValue(value: final history?) =>
              history.days.isEmpty
                  ? Padding(
                      padding: const EdgeInsetsDirectional.symmetric(
                        vertical: 40,
                      ),
                      child: Text(
                        t.noDays,
                        style: ThiyabiText.body,
                        textAlign: TextAlign.center,
                      ),
                    )
                  : _Days(history: history),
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

class _Days extends StatelessWidget {
  const _Days({required this.history});

  final DriverHistory history;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ThiyabiAmount(
          label: t.cashTaken,
          amount: formatMoney(history.cash, localeOf(t)),
          foot: [
            (value: formatNumber(history.missions), label: t.missionsWord),
            (value: formatNumber(history.days.length), label: t.daysWord),
          ],
        ),
        const SizedBox(height: 16),
        for (final day in history.days) ...[
          _Day(key: ValueKey(day.day), day: day),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

/// One day; a tap opens its missions.
class _Day extends StatefulWidget {
  const _Day({super.key, required this.day});

  final DriverDay day;

  @override
  State<_Day> createState() => _DayState();
}

class _DayState extends State<_Day> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final day = widget.day;
    return ThiyabiCard(
      onTap: () => setState(() => _open = !_open),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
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
                      t.missionCount(day.missions.length),
                      style: ThiyabiText.second,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                formatMoney(day.cash, localeOf(t)),
                style: thiyabiText(15, FontWeight.w700),
              ),
              const SizedBox(width: 8),
              AnimatedRotation(
                turns: _open ? 0.5 : 0,
                duration: const Duration(milliseconds: 150),
                child: const Icon(ThiyabiIcons.chevronDown, size: 18),
              ),
            ],
          ),
          if (_open)
            for (final mission in day.missions) ...[
              const Divider(height: 22, color: ThiyabiColors.line),
              Row(
                children: [
                  Icon(
                    mission.type == DriverMissionTypeEnum.delivery
                        ? ThiyabiIcons.delivered
                        : ThiyabiIcons.bag,
                    size: 18,
                    color: ThiyabiColors.muted,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '${mission.type == DriverMissionTypeEnum.delivery ? t.kind_delivery : t.kind_pickup} · ${isolate(mission.orderCode)}',
                      style: ThiyabiText.body,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    [
                      timeOf(t, mission.at),
                      if (mission.cash > 0)
                        formatMoney(mission.cash, localeOf(t)),
                    ].join(' · '),
                    style: ThiyabiText.second,
                  ),
                ],
              ),
            ],
        ],
      ),
    );
  }
}

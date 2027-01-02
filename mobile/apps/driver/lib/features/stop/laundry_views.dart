import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:thiyabi_core/thiyabi_core.dart';
import 'package:thiyabi_ui/thiyabi_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../words.dart';
import '../day/day.dart';
import '../day/day_controller.dart';
import 'frame.dart';
import 'way_view.dart';

/// The bags of one order with their ticks, the same for leaving and for taking.
class _OrderBags extends StatelessWidget {
  const _OrderBags({
    super.key,
    required this.stop,
    required this.ticked,
    required this.onTick,
    this.below,
  });

  final DayStop stop;
  final Set<String> ticked;
  final void Function(String letter, bool on) onTick;
  final Widget? below;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: 14),
      child: ThiyabiCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(isolate(stop.orderCode), style: ThiyabiText.name),
            Text(
              [
                t.bagCount(stop.letters.length),
                if (stop.pieces case final pieces?) t.pieceCount(pieces),
              ].join(' · '),
              style: ThiyabiText.second,
            ),
            const SizedBox(height: 10),
            for (final letter in stop.letters)
              BagTile(
                label: sealOf(stop, letter),
                on: ticked.contains('${stop.id}$letter'),
                onChanged: (on) => onTick('${stop.id}$letter', on),
              ),
            ?below,
          ],
        ),
      ),
    );
  }
}

/// Every bag of the order is ticked.
bool _all(DayStop stop, Set<String> ticked) =>
    stop.letters.isNotEmpty &&
    stop.letters.every((letter) => ticked.contains('${stop.id}$letter'));

bool _some(DayStop stop, Set<String> ticked) =>
    stop.letters.any((letter) => ticked.contains('${stop.id}$letter'));

/// Screen 5, التسليم للمغسلة: everything for this laundry at once. The driver leaves, the laundry confirms on its side.
class DropoffView extends ConsumerStatefulWidget {
  const DropoffView({super.key, required this.day, required this.stop});

  final Day day;
  final DayStop stop;

  @override
  ConsumerState<DropoffView> createState() => _DropoffViewState();
}

class _DropoffViewState extends ConsumerState<DropoffView> with Acting {
  final _ticked = <String>{};

  Future<void> _confirm(List<DayStop> orders) async {
    for (final order in orders) {
      if (!await act(order, 'dropoff', {'bagLetters': order.letters})) return;
      if (!mounted) return;
    }
    // The same visit goes on: the clean bags.
    final day = ref.read(dayProvider).day;
    final take = day
        ?.visit(widget.stop)
        .where((s) => s.kind == StopKind.collect && s.hasDetails)
        .firstOrNull;
    if (take == null) return leave();
    context.pushReplacement('/stop/${take.id}');
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final stop = widget.stop;
    final orders = widget.day.together(stop);
    final full = [
      for (final order in orders)
        if (_all(order, _ticked)) order,
    ];
    // Half an order is not left: either all its bags, or a problem to report.
    final half = orders.any((o) => _some(o, _ticked) && !_all(o, _ticked));
    return StopFrame(
      stop: stop,
      title: laundryOf(t, stop.title),
      subtitle: t.leaveBags(
        orders.fold(0, (sum, order) => sum + order.letters.length),
      ),
      bottom: [
        ThiyabiButton.outline(
          label: t.laundryProblem,
          onPressed: busy
              ? null
              : () => context.push('/stop/${stop.id}/trouble'),
        ),
        if (half || full.isEmpty) MissingText(t.missingDropoff),
        ThiyabiButton(
          label: t.confirmDropoff,
          onPressed: busy || half || full.isEmpty ? null : () => _confirm(full),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TodoTitle(1, t.tickLeft),
          for (final order in orders)
            _OrderBags(
              stop: order,
              ticked: _ticked,
              onTick: (key, on) =>
                  setState(() => on ? _ticked.add(key) : _ticked.remove(key)),
              below: order.laundryDueAt == null
                  ? null
                  : Text(
                      t.dueAt(
                        formatDay(order.laundryDueAt!, localeOf(t)),
                        hourOf(t, order.laundryDueAt!),
                      ),
                      style: ThiyabiText.second,
                    ),
            ),
          Text(t.laundryConfirms, style: ThiyabiText.second),
          RefusalText(refused),
          const SizedBox(height: 16),
          CallButton(stop: stop),
        ],
      ),
    );
  }
}

/// Screen 6, الأخذ من المغسلة: everything that is ready, with one code for the visit.
class CollectView extends ConsumerStatefulWidget {
  const CollectView({super.key, required this.day, required this.stop});

  final Day day;
  final DayStop stop;

  @override
  ConsumerState<CollectView> createState() => _CollectViewState();
}

class _CollectViewState extends ConsumerState<CollectView> with Acting {
  final _ticked = <String>{};
  String _code = '';

  Future<void> _confirm(List<DayStop> orders) async {
    for (final order in orders) {
      final done = await act(order, 'collect', {
        'bagLetters': order.letters,
        'code': _code,
      });
      if (!mounted || !done) return;
    }
    leave();
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final stop = widget.stop;
    final orders = widget.day.together(stop);
    final ready = [
      for (final order in orders)
        if (_all(order, _ticked)) order,
    ];
    final half = orders.any((o) => _some(o, _ticked) && !_all(o, _ticked));
    final notReady = widget.day.notReadyAt(stop);
    final complete = !half && ready.isNotEmpty && _code.length == 4;
    return StopFrame(
      stop: stop,
      title: t.collectTitle,
      subtitle: laundryOf(t, stop.title),
      bottom: [
        ThiyabiButton.outline(
          label: t.wrongBag,
          onPressed: busy
              ? null
              : () => context.push('/stop/${stop.id}/trouble'),
        ),
        if (!complete) MissingText(t.missingCollect),
        ThiyabiButton(
          label: t.confirmCollect,
          onPressed: busy || !complete ? null : () => _confirm(ready),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Before he leaves without them.
          if (notReady.isNotEmpty) ...[
            ThiyabiPromise(
              title: t.notReady(notReady.map(isolate).join(' · ')),
              line: t.notReadyBody,
            ),
            const SizedBox(height: 16),
          ],
          TodoTitle(1, t.tickTaken),
          for (final order in orders)
            _OrderBags(
              key: ValueKey(order.id),
              stop: order,
              ticked: _ticked,
              onTick: (key, on) =>
                  setState(() => on ? _ticked.add(key) : _ticked.remove(key)),
            ),
          const SizedBox(height: 10),
          TodoTitle(2, t.askLaundryCode),
          ThiyabiCode(
            label: t.laundryCode,
            onChanged: (code) => setState(() {
              _code = code;
              refused = null;
            }),
            error: refused == 'code_wrong' ? refusal(t, refused!) : null,
          ),
          if (refused != 'code_wrong') RefusalText(refused),
          const SizedBox(height: 16),
          CallButton(stop: stop),
        ],
      ),
    );
  }
}

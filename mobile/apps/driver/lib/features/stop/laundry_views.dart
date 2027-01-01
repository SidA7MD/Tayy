import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tayy_core/tayy_core.dart';
import 'package:tayy_ui/tayy_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../words.dart';
import '../day/day.dart';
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
      child: TayyCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(isolate(stop.orderCode), style: TayyText.name),
            Text(
              [
                t.bagCount(stop.letters.length),
                if (stop.pieces case final pieces?) t.pieceCount(pieces),
              ].join(' · '),
              style: TayyText.second,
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
    leave();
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
        TayyButton.outline(
          label: t.laundryProblem,
          large: true,
          onPressed: busy
              ? null
              : () => context.push('/stop/${stop.id}/trouble'),
        ),
        if (half || full.isEmpty) MissingText(t.missingDropoff),
        TayyButton(
          label: t.confirmDropoff,
          large: true,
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
                      style: TayyText.second,
                    ),
            ),
          Text(t.laundryConfirms, style: TayyText.second),
          RefusalText(refused),
          const SizedBox(height: 16),
          CallButton(stop: stop),
        ],
      ),
    );
  }
}

/// Screen 6, الأخذ من المغسلة: several ready orders appear together, each with its own code.
class CollectView extends ConsumerStatefulWidget {
  const CollectView({super.key, required this.day, required this.stop});

  final Day day;
  final DayStop stop;

  @override
  ConsumerState<CollectView> createState() => _CollectViewState();
}

class _CollectViewState extends ConsumerState<CollectView> with Acting {
  final _ticked = <String>{};
  final _codes = <String, String>{};

  /// The order that the last refusal is about.
  String? _wrong;

  Future<void> _confirm(List<DayStop> orders) async {
    for (final order in orders) {
      final done = await act(order, 'collect', {
        'bagLetters': order.letters,
        'code': _codes[order.id],
      });
      if (!mounted) return;
      if (!done) return setState(() => _wrong = order.id);
    }
    leave();
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final stop = widget.stop;
    final orders = widget.day.together(stop);
    bool full(DayStop o) => _all(o, _ticked) && _codes[o.id]?.length == 4;
    bool begun(DayStop o) =>
        _some(o, _ticked) || (_codes[o.id]?.isNotEmpty ?? false);
    final ready = orders.where(full).toList();
    final half = orders.any((o) => begun(o) && !full(o));
    return StopFrame(
      stop: stop,
      title: t.collectTitle,
      subtitle: laundryOf(t, stop.title),
      bottom: [
        TayyButton.outline(
          label: t.wrongBag,
          large: true,
          onPressed: busy
              ? null
              : () => context.push('/stop/${stop.id}/trouble'),
        ),
        if (half || ready.isEmpty) MissingText(t.missingCollect),
        TayyButton(
          label: t.confirmCollect,
          large: true,
          onPressed: busy || half || ready.isEmpty
              ? null
              : () => _confirm(ready),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TodoTitle(1, t.tickTaken),
          TodoTitle(2, t.askLaundryCode),
          for (final order in orders)
            _OrderBags(
              key: ValueKey(order.id),
              stop: order,
              ticked: _ticked,
              onTick: (key, on) =>
                  setState(() => on ? _ticked.add(key) : _ticked.remove(key)),
              below: Padding(
                padding: const EdgeInsetsDirectional.only(top: 8),
                child: TayyCode(
                  label: t.laundryCode,
                  onChanged: (code) => setState(() {
                    _codes[order.id] = code;
                    _wrong = null;
                  }),
                  error: _wrong == order.id && refused != null
                      ? refusal(t, refused!)
                      : null,
                ),
              ),
            ),
          CallButton(stop: stop),
        ],
      ),
    );
  }
}

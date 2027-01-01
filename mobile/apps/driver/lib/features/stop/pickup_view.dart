import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tayy_core/tayy_core.dart';
import 'package:tayy_ui/tayy_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../words.dart';
import '../day/day.dart';
import 'frame.dart';
import 'way_view.dart';

/// Screen 4, استلام الأكياس: one seal on each bag in front of the customer, then the customer's code.
class PickupView extends ConsumerStatefulWidget {
  const PickupView({super.key, required this.stop});

  final DayStop stop;

  @override
  ConsumerState<PickupView> createState() => _PickupViewState();
}

class _PickupViewState extends ConsumerState<PickupView> with Acting {
  static const _most = 20;

  /// One entry for each bag: sealed or not yet. How many there really are wins over the booking.
  late final List<bool> _sealed = List.filled(
    widget.stop.bags.clamp(1, _most),
    false,
    growable: true,
  );
  String _code = '';
  String? _noCode;

  bool get _ready =>
      _sealed.every((sealed) => sealed) &&
      (_code.length == 4 || _noCode != null);

  Future<void> _confirm() async {
    final done = await act(widget.stop, 'pickup', {
      'bagLetters': [for (var i = 0; i < _sealed.length; i++) _letter(i)],
      if (_noCode case final reason?)
        'codeMissingReason': reason
      else
        'code': _code,
    });
    if (done) leave();
  }

  String _letter(int i) => String.fromCharCode(65 + i);

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final stop = widget.stop;
    return StopFrame(
      stop: stop,
      title: t.sealTitle,
      subtitle: [isolate(stop.orderCode), stop.title].join(' · '),
      bottom: [
        TayyButton.outline(
          label: t.customerProblem,
          large: true,
          onPressed: busy
              ? null
              : () => context.push('/stop/${stop.id}/trouble'),
        ),
        if (!_ready) MissingText(t.missingPickup),
        TayyButton(
          label: t.confirmPickup,
          large: true,
          onPressed: busy || !_ready ? null : _confirm,
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TodoTitle(1, t.sealBody),
          for (final (i, sealed) in _sealed.indexed)
            BagTile(
              label: sealOf(stop, _letter(i)),
              on: sealed,
              onChanged: (on) => setState(() => _sealed[i] = on),
              // The last one only, so that the letters stay A, B, C.
              onRemove: i == _sealed.length - 1 && i > 0
                  ? () => setState(_sealed.removeLast)
                  : null,
            ),
          TayyButton.outline(
            label: t.addBag,
            large: true,
            onPressed: _sealed.length < _most
                ? () => setState(() => _sealed.add(false))
                : null,
          ),
          const SizedBox(height: 24),
          TodoTitle(2, t.askCode),
          if (_noCode == null) ...[
            TayyCode(
              label: t.customerCode,
              onChanged: (code) => setState(() {
                _code = code;
                refused = null;
              }),
              error: refused == 'code_wrong' ? refusal(t, refused!) : null,
            ),
            const SizedBox(height: 6),
            Text(t.customerCodeWhy, style: TayyText.second),
            const SizedBox(height: 4),
            TextButton(
              onPressed: () => setState(() => _noCode = 'no_phone'),
              child: Text(t.noCode, style: TayyText.name),
            ),
          ] else ...[
            Text(t.noCodeWhy, style: TayyText.name),
            const SizedBox(height: 8),
            for (final (reason, label) in [
              ('no_phone', t.noCode_no_phone),
              ('refused', t.noCode_refused),
              ('other', t.noCode_other),
            ]) ...[
              TayyToggle(
                label: label,
                on: _noCode == reason,
                onChanged: (_) => setState(() => _noCode = reason),
              ),
              const SizedBox(height: 8),
            ],
            TextButton(
              onPressed: () => setState(() {
                _noCode = null;
                _code = '';
              }),
              child: Text(t.haveCode, style: TayyText.name),
            ),
          ],
          if (refused != 'code_wrong') RefusalText(refused),
          const SizedBox(height: 16),
          CallButton(stop: stop),
        ],
      ),
    );
  }
}

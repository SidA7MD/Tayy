import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tayy_core/tayy_core.dart';
import 'package:tayy_ui/tayy_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../words.dart';
import '../day/day.dart';
import 'frame.dart';
import 'way_view.dart';

/// Screen 7, التوصيل والدفع. The amount comes from the API; paid in the app, there is nothing to choose.
class DeliverView extends ConsumerStatefulWidget {
  const DeliverView({super.key, required this.stop});

  final DayStop stop;

  @override
  ConsumerState<DeliverView> createState() => _DeliverViewState();
}

class _DeliverViewState extends ConsumerState<DeliverView> with Acting {
  final _reference = TextEditingController();
  String _method = 'cash';
  bool _given = false;

  @override
  void dispose() {
    _reference.dispose();
    super.dispose();
  }

  Future<void> _confirm(int due) async {
    final method = due == 0 ? 'already_paid' : _method;
    final done = await act(widget.stop, 'deliver', {
      'method': method,
      'amount': due,
      if (method == 'bankily') 'reference': _reference.text.trim(),
    });
    if (done) leave();
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final stop = widget.stop;
    final due = stop.amountDue;
    final transfer = due != 0 && _method == 'bankily';
    final ready = _given && (!transfer || _reference.text.trim().isNotEmpty);
    return StopFrame(
      stop: stop,
      title: stop.title,
      subtitle: [secondOf(t, stop), isolate(stop.orderCode)].join(' · '),
      bottom: [
        TayyButton.outline(
          label: t.customerProblem,
          large: true,
          onPressed: busy
              ? null
              : () => context.push('/stop/${stop.id}/trouble'),
        ),
        if (!ready)
          MissingText(
            transfer && _reference.text.trim().isEmpty
                ? t.missingReference
                : t.missingDelivery,
          ),
        TayyButton(
          label: t.confirmDelivery,
          large: true,
          onPressed: due == null || busy || !ready ? null : () => _confirm(due),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TodoTitle(1, due == 0 ? t.nothingToTake : t.takeMoney),
          TayyCard(
            child: Column(
              children: [
                Text(t.amountDue, style: TayyText.second),
                const SizedBox(height: 4),
                if (due == 0)
                  TayyBadge(label: t.paid, tone: BadgeTone.green)
                else
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      due == null ? '—' : formatMoney(due, localeOf(t)),
                      style: tayyText(40, FontWeight.w700),
                    ),
                  ),
                const SizedBox(height: 4),
                Text(
                  [
                    t.bagCount(stop.bags),
                    if (stop.pieces case final pieces?) t.pieceCount(pieces),
                  ].join(' · '),
                  style: TayyText.second,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (due != 0) ...[
            Row(
              children: [
                for (final (i, (method, label)) in [
                  ('cash', t.cash),
                  ('bankily', t.bankily),
                ].indexed) ...[
                  if (i > 0) const SizedBox(width: 10),
                  Expanded(
                    child: TayyToggle(
                      label: label,
                      on: _method == method,
                      onChanged: (_) => setState(() => _method = method),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 14),
          ],
          if (transfer) ...[
            TayyField(
              label: t.bankilyReference,
              controller: _reference,
              ltr: true,
              maxLength: 60,
              onChanged: (_) => setState(() {}),
              error: refused == 'reference_used' ? refusal(t, refused!) : null,
            ),
            const SizedBox(height: 14),
          ],
          const SizedBox(height: 10),
          TodoTitle(2, t.giveBags),
          TayyToggle(
            label: t.bagsGiven,
            on: _given,
            onChanged: (on) => setState(() => _given = on),
          ),
          if (refused != 'reference_used') RefusalText(refused),
          const SizedBox(height: 16),
          CallButton(stop: stop),
        ],
      ),
    );
  }
}

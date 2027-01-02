import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thiyabi_core/thiyabi_core.dart';
import 'package:thiyabi_ui/thiyabi_ui.dart';

import '../../calls.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../day/day.dart';
import '../day/day_controller.dart';
import 'frame.dart';
import 'way_view.dart';

/// When a stop goes wrong: a reason, a photo if it helps, and what happens next (docs/05-mobile.md).
class TroubleView extends ConsumerStatefulWidget {
  const TroubleView({super.key, required this.stopId});

  final String stopId;

  @override
  ConsumerState<TroubleView> createState() => _TroubleViewState();
}

class _TroubleViewState extends ConsumerState<TroubleView> with Acting {
  /// "Nobody answers" comes after ten minutes of waiting and two calls.
  static const _wait = Duration(minutes: 10);
  static const _calls = 2;

  final _note = TextEditingController();
  late final Timer _timer;
  String? _reason;
  String? _photo;

  /// The order with the wrong bags, when several are at the same laundry.
  String? _order;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(
      const Duration(seconds: 15),
      (_) => setState(() {}), // the ten minutes go by
    );
  }

  @override
  void dispose() {
    _timer.cancel();
    _note.dispose();
    super.dispose();
  }

  Future<void> _confirm(List<DayStop> stops) async {
    final body = {
      'reason': _reason,
      if (_note.text.trim().isNotEmpty) 'note': _note.text.trim(),
    };
    for (final (i, stop) in stops.indexed) {
      // One photo belongs to one problem.
      if (!await act(stop, 'fail', body, i == 0 ? _photo : null)) return;
      if (!mounted) return;
    }
    leave();
  }

  Future<void> _takePhoto() async {
    final path = await ref.read(cameraProvider)();
    if (path != null && mounted) setState(() => _photo = path);
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final day = ref.watch(dayProvider).day;
    final stop = day?.find(widget.stopId);
    if (day == null || stop == null || !stop.hasDetails) {
      return const Scaffold();
    }

    final together = stop.atLaundry ? day.together(stop) : [stop];
    final now = ref.read(clockProvider)();
    final waited =
        stop.arrivedAt != null &&
        now.difference(stop.arrivedAt!) >= _wait &&
        stop.calls >= _calls;
    final reasons = stop.atLaundry
        ? [
            ('bag_mismatch', t.reason_bag_mismatch, true),
            ('laundry_closed', t.reason_laundry_closed, true),
            ('other', t.reason_other, true),
          ]
        : [
            ('no_answer', t.reason_no_answer, waited),
            ('absent', t.reason_absent, true),
            ('refused', t.reason_refused, true),
            ('wrong_address', t.reason_wrong_address, true),
            ('other', t.reason_other, true),
          ];
    final asksOrder = _reason == 'bag_mismatch' && together.length > 1;
    final order = together.where((s) => s.id == _order).firstOrNull;
    // A closed laundry takes none of its orders; anything else is about one.
    final concerned = _reason == 'laundry_closed'
        ? day.visit(stop).where((s) => s.hasDetails).toList()
        : [asksOrder ? order : stop].nonNulls.toList();
    return StopFrame(
      stop: stop,
      title: t.troubleTitle,
      steps: false,
      subtitle: stop.title,
      bottom: [
        ThiyabiButton(
          label: t.closeStop,
          onPressed: busy || _reason == null || concerned.isEmpty
              ? null
              : () => _confirm(concerned),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (reason, label, allowed) in reasons) ...[
            Opacity(
              opacity: allowed ? 1 : 0.5,
              child: ThiyabiToggle(
                label: label,
                on: _reason == reason,
                single: true,
                onChanged: (_) {
                  if (allowed) setState(() => _reason = reason);
                },
              ),
            ),
            const SizedBox(height: 8),
          ],
          if (!stop.atLaundry && !waited) ...[
            Text(t.noAnswerRule(stop.calls), style: ThiyabiText.second),
            const SizedBox(height: 10),
            CallButton(stop: stop),
            const SizedBox(height: 16),
          ],
          if (asksOrder) ...[
            const SizedBox(height: 8),
            Text(t.whichOrder, style: ThiyabiText.name),
            const SizedBox(height: 8),
            for (final one in together) ...[
              ThiyabiToggle(
                label: isolate(one.orderCode),
                on: one.id == _order,
                single: true,
                onChanged: (_) => setState(() => _order = one.id),
              ),
              const SizedBox(height: 8),
            ],
          ],
          if (_reason case final reason?) ...[
            const SizedBox(height: 8),
            ThiyabiField(label: t.note, controller: _note, maxLength: 300),
            const SizedBox(height: 10),
            ThiyabiButton.outline(
              icon: ThiyabiIcons.camera,
              label: _photo == null
                  ? (reason == 'bag_mismatch' ? t.photoAsked : t.photo)
                  : t.photoTaken,
              onPressed: busy ? null : _takePhoto,
            ),
            const SizedBox(height: 16),
            Text(switch (reason) {
              'bag_mismatch' => t.next_bag_mismatch,
              'laundry_closed' => t.next_laundry_closed,
              _ when stop.kind == StopKind.delivery => t.next_delivery,
              _ => t.next_dispatch,
            }, style: ThiyabiText.body),
          ],
          RefusalText(refused),
        ],
      ),
    );
  }
}

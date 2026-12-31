import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tayy_api/session/session.dart';
import 'package:tayy_api/tayy_api.dart';
import 'package:tayy_core/tayy_core.dart';
import 'package:tayy_ui/tayy_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../words.dart';
import 'booking_controller.dart';

/// A day without an hour arrives as midnight on this phone. Nouakchott's days are UTC days.
DateTime _dayOf(SlotDay day) =>
    DateTime.utc(day.day.year, day.day.month, day.day.day);

/// "Décembre 2026 – janvier 2027", or one month when the days share it.
String? monthsOf(L10n t, List<SlotDay> days) => days.isEmpty
    ? null
    : sentence(
        {
          formatMonthYear(_dayOf(days.first), localeOf(t)),
          formatMonthYear(_dayOf(days.last), localeOf(t)),
        }.join(' – '),
      );

/// The chosen address, else the default one. Null without any.
Address? addressOf(List<Address>? addresses, String? id) {
  if (addresses == null || addresses.isEmpty) return null;
  for (final address in addresses) {
    if (address.id == id) return address;
  }
  return addresses.first; // the API sends the default one first
}

/// The days, the windows of one day, and the promise of the chosen one. Full and past windows stay, in grey.
class SlotPicker extends ConsumerStatefulWidget {
  const SlotPicker({super.key, required this.selected, required this.onSelect});

  final Slot? selected;
  final ValueChanged<Slot> onSelect;

  @override
  ConsumerState<SlotPicker> createState() => _SlotPickerState();
}

class _SlotPickerState extends ConsumerState<SlotPicker> {
  /// The day the person tapped. Before that: the chosen window's day, else the first one with a free window.
  DateTime? _tapped;

  static bool _free(Slot slot) => slot.state == SlotStateEnum.open;

  SlotDay _shown(List<SlotDay> days) {
    final chosen = widget.selected?.id;
    return days
            .where((d) => _tapped != null && _dayOf(d) == _tapped)
            .firstOrNull ??
        days.where((d) => d.slots.any((s) => s.id == chosen)).firstOrNull ??
        days.where((d) => d.slots.any(_free)).firstOrNull ??
        days.first;
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final now = ref.watch(clockProvider)();
    return switch (ref.watch(slotsProvider)) {
      AsyncValue(value: final days?) when days.isNotEmpty => _days(
        t,
        days,
        now,
      ),
      AsyncValue(hasValue: true) => Text(t.noWindow, style: TayyText.body),
      AsyncError(:final error) => _TryAgain(
        error: error,
        onPressed: () => ref.invalidate(slotsProvider),
      ),
      _ => const Center(child: CircularProgressIndicator()),
    };
  }

  Widget _days(L10n t, List<SlotDay> days, DateTime now) {
    final locale = localeOf(t);
    final shown = _shown(days);
    final today = now.toUtc();
    bool isToday(DateTime day) =>
        day == DateTime.utc(today.year, today.month, today.day);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            for (final (i, day) in days.indexed) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                child: TayyDayChip(
                  name: sentence(
                    isToday(_dayOf(day))
                        ? t.today
                        : formatWeekday(_dayOf(day), locale),
                  ),
                  number: _dayOf(day).day,
                  selected: day == shown,
                  onTap: () => setState(() => _tapped = _dayOf(day)),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 16),
        if (shown.slots.isEmpty) Text(t.noSlotThatDay, style: TayyText.second),
        for (final slot in shown.slots) ...[
          _SlotRow(
            slot: slot,
            selected: slot.id == widget.selected?.id,
            onTap: () => widget.onSelect(slot),
          ),
          const SizedBox(height: 10),
        ],
        if (widget.selected case final slot?)
          TayyPromise(
            title: t.returnTitle,
            line: sentence(beforeOf(t, slot.returnBy, now)),
          ),
      ],
    );
  }
}

class _SlotRow extends StatelessWidget {
  const _SlotRow({
    required this.slot,
    required this.selected,
    required this.onTap,
  });

  final Slot slot;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final free = slot.state == SlotStateEnum.open;
    return Semantics(
      selected: selected,
      enabled: free,
      child: Material(
        color: free ? TayyColors.card : TayyColors.page,
        shape: RoundedRectangleBorder(
          borderRadius: TayyRadius.card,
          side: BorderSide(
            color: selected ? TayyColors.navy : TayyColors.line,
            width: selected ? 1.5 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: free ? onTap : null,
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    hoursOf(t, slot),
                    style: tayyText(
                      15,
                      free ? FontWeight.w600 : FontWeight.w400,
                      color: free ? TayyColors.navy : TayyColors.muted,
                    ),
                  ),
                ),
                if (free)
                  TayyRadio(selected: selected)
                else
                  Text(switch (slot.state) {
                    SlotStateEnum.full => t.slot_full,
                    SlotStateEnum.past => t.slot_past,
                    _ => t.slot_closed,
                  }, style: TayyText.second),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The saved addresses. One in a district that is closed stays, and says so.
class AddressPicker extends ConsumerWidget {
  const AddressPicker({
    super.key,
    required this.selected,
    required this.onSelect,
  });

  final Address? selected;
  final ValueChanged<Address> onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = L10n.of(context);
    return switch (ref.watch(addressesProvider)) {
      AsyncValue(value: final addresses?) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (addresses.isEmpty) Text(t.noAddress, style: TayyText.body),
          for (final address in addresses) ...[
            TayyRow(
              icon: switch (address.kind) {
                AddressKindEnum.home => Icons.home_outlined,
                AddressKindEnum.work => Icons.work_outline,
                _ => Icons.location_on_outlined,
              },
              tone: address.kind == AddressKindEnum.work
                  ? BadgeTone.blue
                  : BadgeTone.amber,
              title: address.label,
              second: address.zone.isOpen ? address.line : t.error_zone_closed,
              trailing: TayyRadio(selected: address.id == selected?.id),
              selected: address.id == selected?.id,
              onTap: () => onSelect(address),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
      AsyncError(:final error) => _TryAgain(
        error: error,
        onPressed: () => ref.invalidate(addressesProvider),
      ),
      _ => const Center(child: CircularProgressIndicator()),
    };
  }
}

class _TryAgain extends StatelessWidget {
  const _TryAgain({required this.error, required this.onPressed});

  final Object error;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          ApiProblem.from(error).offline ? t.offlineBody : t.errorBody,
          style: TayyText.body,
        ),
        const SizedBox(height: 12),
        TayyButton.outline(label: t.retry, onPressed: onPressed),
      ],
    );
  }
}

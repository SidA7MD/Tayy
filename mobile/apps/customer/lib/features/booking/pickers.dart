import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thiyabi_api/session/session.dart';
import 'package:thiyabi_api/thiyabi_api.dart';
import 'package:thiyabi_core/thiyabi_core.dart';
import 'package:thiyabi_ui/thiyabi_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../words.dart';
import '../addresses/addresses_controller.dart';
import '../addresses/addresses_view.dart';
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
      AsyncValue(hasValue: true) => Text(t.noWindow, style: ThiyabiText.body),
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
                child: ThiyabiDayChip(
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
        if (shown.slots.isEmpty)
          Text(t.noSlotThatDay, style: ThiyabiText.second),
        for (final slot in shown.slots) ...[
          _SlotRow(
            slot: slot,
            selected: slot.id == widget.selected?.id,
            onTap: () => widget.onSelect(slot),
          ),
          const SizedBox(height: 10),
        ],
        if (widget.selected case final slot?)
          ThiyabiPromise(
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
        color: free ? ThiyabiColors.card : ThiyabiColors.page,
        shape: RoundedRectangleBorder(
          borderRadius: ThiyabiRadius.card,
          side: BorderSide(
            color: selected ? ThiyabiColors.navy : ThiyabiColors.line,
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
                    style: thiyabiText(
                      15,
                      free ? FontWeight.w600 : FontWeight.w400,
                      color: free ? ThiyabiColors.navy : ThiyabiColors.muted,
                    ),
                  ),
                ),
                if (free)
                  ThiyabiRadio(selected: selected)
                else
                  Text(switch (slot.state) {
                    SlotStateEnum.full => t.slot_full,
                    SlotStateEnum.past => t.slot_past,
                    _ => t.slot_closed,
                  }, style: ThiyabiText.second),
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
          if (addresses.isEmpty) Text(t.noAddress, style: ThiyabiText.body),
          for (final address in addresses) ...[
            ThiyabiRow(
              icon: addressIcon(address.kind).$1,
              tone: addressIcon(address.kind).$2,
              title: address.label,
              second: address.zone.isOpen ? address.line : t.error_zone_closed,
              trailing: ThiyabiRadio(selected: address.id == selected?.id),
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
          style: ThiyabiText.body,
        ),
        const SizedBox(height: 12),
        ThiyabiButton.outline(label: t.retry, onPressed: onPressed),
      ],
    );
  }
}

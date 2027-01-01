// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'slot_day.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$SlotDayCWProxy {
  SlotDay day(DateTime day);

  SlotDay slots(List<Slot> slots);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `SlotDay(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// SlotDay(...).copyWith(id: 12, name: "My name")
  /// ```
  SlotDay call({DateTime day, List<Slot> slots});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfSlotDay.copyWith(...)` or call `instanceOfSlotDay.copyWith.fieldName(value)` for a single field.
class _$SlotDayCWProxyImpl implements _$SlotDayCWProxy {
  const _$SlotDayCWProxyImpl(this._value);

  final SlotDay _value;

  @override
  SlotDay day(DateTime day) => call(day: day);

  @override
  SlotDay slots(List<Slot> slots) => call(slots: slots);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `SlotDay(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// SlotDay(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  SlotDay call({
    Object? day = const $CopyWithPlaceholder(),
    Object? slots = const $CopyWithPlaceholder(),
  }) {
    return SlotDay(
      day: day == const $CopyWithPlaceholder() || day == null
          ? _value.day
          // ignore: cast_nullable_to_non_nullable
          : day as DateTime,
      slots: slots == const $CopyWithPlaceholder() || slots == null
          ? _value.slots
          // ignore: cast_nullable_to_non_nullable
          : slots as List<Slot>,
    );
  }
}

extension $SlotDayCopyWith on SlotDay {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfSlotDay.copyWith(...)` or `instanceOfSlotDay.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$SlotDayCWProxy get copyWith => _$SlotDayCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SlotDay _$SlotDayFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SlotDay', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['day', 'slots']);
      final val = SlotDay(
        day: $checkedConvert('day', (v) => DateTime.parse(v as String)),
        slots: $checkedConvert(
          'slots',
          (v) => (v as List<dynamic>)
              .map((e) => Slot.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$SlotDayToJson(SlotDay instance) => <String, dynamic>{
  'day': instance.day.toIso8601String(),
  'slots': instance.slots.map((e) => e.toJson()).toList(),
};

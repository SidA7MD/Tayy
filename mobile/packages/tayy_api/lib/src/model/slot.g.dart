// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'slot.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$SlotCWProxy {
  Slot id(String id);

  Slot from(DateTime from);

  Slot to(DateTime to);

  Slot state(SlotStateEnum state);

  Slot returnBy(DateTime returnBy);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Slot(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Slot(...).copyWith(id: 12, name: "My name")
  /// ```
  Slot call({
    String id,
    DateTime from,
    DateTime to,
    SlotStateEnum state,
    DateTime returnBy,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfSlot.copyWith(...)` or call `instanceOfSlot.copyWith.fieldName(value)` for a single field.
class _$SlotCWProxyImpl implements _$SlotCWProxy {
  const _$SlotCWProxyImpl(this._value);

  final Slot _value;

  @override
  Slot id(String id) => call(id: id);

  @override
  Slot from(DateTime from) => call(from: from);

  @override
  Slot to(DateTime to) => call(to: to);

  @override
  Slot state(SlotStateEnum state) => call(state: state);

  @override
  Slot returnBy(DateTime returnBy) => call(returnBy: returnBy);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Slot(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Slot(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  Slot call({
    Object? id = const $CopyWithPlaceholder(),
    Object? from = const $CopyWithPlaceholder(),
    Object? to = const $CopyWithPlaceholder(),
    Object? state = const $CopyWithPlaceholder(),
    Object? returnBy = const $CopyWithPlaceholder(),
  }) {
    return Slot(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      from: from == const $CopyWithPlaceholder() || from == null
          ? _value.from
          // ignore: cast_nullable_to_non_nullable
          : from as DateTime,
      to: to == const $CopyWithPlaceholder() || to == null
          ? _value.to
          // ignore: cast_nullable_to_non_nullable
          : to as DateTime,
      state: state == const $CopyWithPlaceholder() || state == null
          ? _value.state
          // ignore: cast_nullable_to_non_nullable
          : state as SlotStateEnum,
      returnBy: returnBy == const $CopyWithPlaceholder() || returnBy == null
          ? _value.returnBy
          // ignore: cast_nullable_to_non_nullable
          : returnBy as DateTime,
    );
  }
}

extension $SlotCopyWith on Slot {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfSlot.copyWith(...)` or `instanceOfSlot.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$SlotCWProxy get copyWith => _$SlotCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Slot _$SlotFromJson(Map<String, dynamic> json) => $checkedCreate('Slot', json, (
  $checkedConvert,
) {
  $checkKeys(
    json,
    requiredKeys: const ['id', 'from', 'to', 'state', 'returnBy'],
  );
  final val = Slot(
    id: $checkedConvert('id', (v) => v as String),
    from: $checkedConvert('from', (v) => DateTime.parse(v as String)),
    to: $checkedConvert('to', (v) => DateTime.parse(v as String)),
    state: $checkedConvert(
      'state',
      (v) => $enumDecode(
        _$SlotStateEnumEnumMap,
        v,
        unknownValue: SlotStateEnum.unknownDefaultOpenApi,
      ),
    ),
    returnBy: $checkedConvert('returnBy', (v) => DateTime.parse(v as String)),
  );
  return val;
});

Map<String, dynamic> _$SlotToJson(Slot instance) => <String, dynamic>{
  'id': instance.id,
  'from': instance.from.toIso8601String(),
  'to': instance.to.toIso8601String(),
  'state': _$SlotStateEnumEnumMap[instance.state]!,
  'returnBy': instance.returnBy.toIso8601String(),
};

const _$SlotStateEnumEnumMap = {
  SlotStateEnum.open: 'open',
  SlotStateEnum.full: 'full',
  SlotStateEnum.closed: 'closed',
  SlotStateEnum.past: 'past',
  SlotStateEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};

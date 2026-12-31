// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'slot_template.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$SlotTemplateCWProxy {
  SlotTemplate id(String id);

  SlotTemplate weekday(int weekday);

  SlotTemplate from(String from);

  SlotTemplate to(String to);

  SlotTemplate capacity(int capacity);

  SlotTemplate cutoffMinutes(int cutoffMinutes);

  SlotTemplate returnDays(int returnDays);

  SlotTemplate returnBy(String returnBy);

  SlotTemplate laundryReadyBy(String laundryReadyBy);

  SlotTemplate isActive(bool isActive);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `SlotTemplate(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// SlotTemplate(...).copyWith(id: 12, name: "My name")
  /// ```
  SlotTemplate call({
    String id,
    int weekday,
    String from,
    String to,
    int capacity,
    int cutoffMinutes,
    int returnDays,
    String returnBy,
    String laundryReadyBy,
    bool isActive,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfSlotTemplate.copyWith(...)` or call `instanceOfSlotTemplate.copyWith.fieldName(value)` for a single field.
class _$SlotTemplateCWProxyImpl implements _$SlotTemplateCWProxy {
  const _$SlotTemplateCWProxyImpl(this._value);

  final SlotTemplate _value;

  @override
  SlotTemplate id(String id) => call(id: id);

  @override
  SlotTemplate weekday(int weekday) => call(weekday: weekday);

  @override
  SlotTemplate from(String from) => call(from: from);

  @override
  SlotTemplate to(String to) => call(to: to);

  @override
  SlotTemplate capacity(int capacity) => call(capacity: capacity);

  @override
  SlotTemplate cutoffMinutes(int cutoffMinutes) =>
      call(cutoffMinutes: cutoffMinutes);

  @override
  SlotTemplate returnDays(int returnDays) => call(returnDays: returnDays);

  @override
  SlotTemplate returnBy(String returnBy) => call(returnBy: returnBy);

  @override
  SlotTemplate laundryReadyBy(String laundryReadyBy) =>
      call(laundryReadyBy: laundryReadyBy);

  @override
  SlotTemplate isActive(bool isActive) => call(isActive: isActive);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `SlotTemplate(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// SlotTemplate(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  SlotTemplate call({
    Object? id = const $CopyWithPlaceholder(),
    Object? weekday = const $CopyWithPlaceholder(),
    Object? from = const $CopyWithPlaceholder(),
    Object? to = const $CopyWithPlaceholder(),
    Object? capacity = const $CopyWithPlaceholder(),
    Object? cutoffMinutes = const $CopyWithPlaceholder(),
    Object? returnDays = const $CopyWithPlaceholder(),
    Object? returnBy = const $CopyWithPlaceholder(),
    Object? laundryReadyBy = const $CopyWithPlaceholder(),
    Object? isActive = const $CopyWithPlaceholder(),
  }) {
    return SlotTemplate(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      weekday: weekday == const $CopyWithPlaceholder() || weekday == null
          ? _value.weekday
          // ignore: cast_nullable_to_non_nullable
          : weekday as int,
      from: from == const $CopyWithPlaceholder() || from == null
          ? _value.from
          // ignore: cast_nullable_to_non_nullable
          : from as String,
      to: to == const $CopyWithPlaceholder() || to == null
          ? _value.to
          // ignore: cast_nullable_to_non_nullable
          : to as String,
      capacity: capacity == const $CopyWithPlaceholder() || capacity == null
          ? _value.capacity
          // ignore: cast_nullable_to_non_nullable
          : capacity as int,
      cutoffMinutes:
          cutoffMinutes == const $CopyWithPlaceholder() || cutoffMinutes == null
          ? _value.cutoffMinutes
          // ignore: cast_nullable_to_non_nullable
          : cutoffMinutes as int,
      returnDays:
          returnDays == const $CopyWithPlaceholder() || returnDays == null
          ? _value.returnDays
          // ignore: cast_nullable_to_non_nullable
          : returnDays as int,
      returnBy: returnBy == const $CopyWithPlaceholder() || returnBy == null
          ? _value.returnBy
          // ignore: cast_nullable_to_non_nullable
          : returnBy as String,
      laundryReadyBy:
          laundryReadyBy == const $CopyWithPlaceholder() ||
              laundryReadyBy == null
          ? _value.laundryReadyBy
          // ignore: cast_nullable_to_non_nullable
          : laundryReadyBy as String,
      isActive: isActive == const $CopyWithPlaceholder() || isActive == null
          ? _value.isActive
          // ignore: cast_nullable_to_non_nullable
          : isActive as bool,
    );
  }
}

extension $SlotTemplateCopyWith on SlotTemplate {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfSlotTemplate.copyWith(...)` or `instanceOfSlotTemplate.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$SlotTemplateCWProxy get copyWith => _$SlotTemplateCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SlotTemplate _$SlotTemplateFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SlotTemplate', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'weekday',
          'from',
          'to',
          'capacity',
          'cutoffMinutes',
          'returnDays',
          'returnBy',
          'laundryReadyBy',
          'isActive',
        ],
      );
      final val = SlotTemplate(
        id: $checkedConvert('id', (v) => v as String),
        weekday: $checkedConvert('weekday', (v) => (v as num).toInt()),
        from: $checkedConvert('from', (v) => v as String),
        to: $checkedConvert('to', (v) => v as String),
        capacity: $checkedConvert('capacity', (v) => (v as num).toInt()),
        cutoffMinutes: $checkedConvert(
          'cutoffMinutes',
          (v) => (v as num).toInt(),
        ),
        returnDays: $checkedConvert('returnDays', (v) => (v as num).toInt()),
        returnBy: $checkedConvert('returnBy', (v) => v as String),
        laundryReadyBy: $checkedConvert('laundryReadyBy', (v) => v as String),
        isActive: $checkedConvert('isActive', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$SlotTemplateToJson(SlotTemplate instance) =>
    <String, dynamic>{
      'id': instance.id,
      'weekday': instance.weekday,
      'from': instance.from,
      'to': instance.to,
      'capacity': instance.capacity,
      'cutoffMinutes': instance.cutoffMinutes,
      'returnDays': instance.returnDays,
      'returnBy': instance.returnBy,
      'laundryReadyBy': instance.laundryReadyBy,
      'isActive': instance.isActive,
    };

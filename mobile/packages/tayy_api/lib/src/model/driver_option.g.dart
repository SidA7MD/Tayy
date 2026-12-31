// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'driver_option.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$DriverOptionCWProxy {
  DriverOption id(String id);

  DriverOption name(String name);

  DriverOption onDuty(bool onDuty);

  DriverOption stopsThatDay(int stopsThatDay);

  DriverOption servesZone(bool servesZone);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `DriverOption(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// DriverOption(...).copyWith(id: 12, name: "My name")
  /// ```
  DriverOption call({
    String id,
    String name,
    bool onDuty,
    int stopsThatDay,
    bool servesZone,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfDriverOption.copyWith(...)` or call `instanceOfDriverOption.copyWith.fieldName(value)` for a single field.
class _$DriverOptionCWProxyImpl implements _$DriverOptionCWProxy {
  const _$DriverOptionCWProxyImpl(this._value);

  final DriverOption _value;

  @override
  DriverOption id(String id) => call(id: id);

  @override
  DriverOption name(String name) => call(name: name);

  @override
  DriverOption onDuty(bool onDuty) => call(onDuty: onDuty);

  @override
  DriverOption stopsThatDay(int stopsThatDay) =>
      call(stopsThatDay: stopsThatDay);

  @override
  DriverOption servesZone(bool servesZone) => call(servesZone: servesZone);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `DriverOption(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// DriverOption(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  DriverOption call({
    Object? id = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? onDuty = const $CopyWithPlaceholder(),
    Object? stopsThatDay = const $CopyWithPlaceholder(),
    Object? servesZone = const $CopyWithPlaceholder(),
  }) {
    return DriverOption(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      name: name == const $CopyWithPlaceholder() || name == null
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      onDuty: onDuty == const $CopyWithPlaceholder() || onDuty == null
          ? _value.onDuty
          // ignore: cast_nullable_to_non_nullable
          : onDuty as bool,
      stopsThatDay:
          stopsThatDay == const $CopyWithPlaceholder() || stopsThatDay == null
          ? _value.stopsThatDay
          // ignore: cast_nullable_to_non_nullable
          : stopsThatDay as int,
      servesZone:
          servesZone == const $CopyWithPlaceholder() || servesZone == null
          ? _value.servesZone
          // ignore: cast_nullable_to_non_nullable
          : servesZone as bool,
    );
  }
}

extension $DriverOptionCopyWith on DriverOption {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfDriverOption.copyWith(...)` or `instanceOfDriverOption.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$DriverOptionCWProxy get copyWith => _$DriverOptionCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DriverOption _$DriverOptionFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('DriverOption', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['id', 'name', 'onDuty', 'stopsThatDay', 'servesZone'],
  );
  final val = DriverOption(
    id: $checkedConvert('id', (v) => v as String),
    name: $checkedConvert('name', (v) => v as String),
    onDuty: $checkedConvert('onDuty', (v) => v as bool),
    stopsThatDay: $checkedConvert('stopsThatDay', (v) => (v as num).toInt()),
    servesZone: $checkedConvert('servesZone', (v) => v as bool),
  );
  return val;
});

Map<String, dynamic> _$DriverOptionToJson(DriverOption instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'onDuty': instance.onDuty,
      'stopsThatDay': instance.stopsThatDay,
      'servesZone': instance.servesZone,
    };

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'driver_day.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$DriverDayCWProxy {
  DriverDay day(DateTime day);

  DriverDay cash(int cash);

  DriverDay missions(List<DriverMission> missions);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `DriverDay(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// DriverDay(...).copyWith(id: 12, name: "My name")
  /// ```
  DriverDay call({DateTime day, int cash, List<DriverMission> missions});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfDriverDay.copyWith(...)` or call `instanceOfDriverDay.copyWith.fieldName(value)` for a single field.
class _$DriverDayCWProxyImpl implements _$DriverDayCWProxy {
  const _$DriverDayCWProxyImpl(this._value);

  final DriverDay _value;

  @override
  DriverDay day(DateTime day) => call(day: day);

  @override
  DriverDay cash(int cash) => call(cash: cash);

  @override
  DriverDay missions(List<DriverMission> missions) => call(missions: missions);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `DriverDay(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// DriverDay(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  DriverDay call({
    Object? day = const $CopyWithPlaceholder(),
    Object? cash = const $CopyWithPlaceholder(),
    Object? missions = const $CopyWithPlaceholder(),
  }) {
    return DriverDay(
      day: day == const $CopyWithPlaceholder() || day == null
          ? _value.day
          // ignore: cast_nullable_to_non_nullable
          : day as DateTime,
      cash: cash == const $CopyWithPlaceholder() || cash == null
          ? _value.cash
          // ignore: cast_nullable_to_non_nullable
          : cash as int,
      missions: missions == const $CopyWithPlaceholder() || missions == null
          ? _value.missions
          // ignore: cast_nullable_to_non_nullable
          : missions as List<DriverMission>,
    );
  }
}

extension $DriverDayCopyWith on DriverDay {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfDriverDay.copyWith(...)` or `instanceOfDriverDay.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$DriverDayCWProxy get copyWith => _$DriverDayCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DriverDay _$DriverDayFromJson(Map<String, dynamic> json) =>
    $checkedCreate('DriverDay', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['day', 'cash', 'missions']);
      final val = DriverDay(
        day: $checkedConvert('day', (v) => DateTime.parse(v as String)),
        cash: $checkedConvert('cash', (v) => (v as num).toInt()),
        missions: $checkedConvert(
          'missions',
          (v) => (v as List<dynamic>)
              .map((e) => DriverMission.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$DriverDayToJson(DriverDay instance) => <String, dynamic>{
  'day': instance.day.toIso8601String(),
  'cash': instance.cash,
  'missions': instance.missions.map((e) => e.toJson()).toList(),
};

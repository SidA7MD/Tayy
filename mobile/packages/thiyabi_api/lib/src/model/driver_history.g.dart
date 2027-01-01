// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'driver_history.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$DriverHistoryCWProxy {
  DriverHistory month(String month);

  DriverHistory missions(int missions);

  DriverHistory cash(int cash);

  DriverHistory days(List<DriverDay> days);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `DriverHistory(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// DriverHistory(...).copyWith(id: 12, name: "My name")
  /// ```
  DriverHistory call({
    String month,
    int missions,
    int cash,
    List<DriverDay> days,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfDriverHistory.copyWith(...)` or call `instanceOfDriverHistory.copyWith.fieldName(value)` for a single field.
class _$DriverHistoryCWProxyImpl implements _$DriverHistoryCWProxy {
  const _$DriverHistoryCWProxyImpl(this._value);

  final DriverHistory _value;

  @override
  DriverHistory month(String month) => call(month: month);

  @override
  DriverHistory missions(int missions) => call(missions: missions);

  @override
  DriverHistory cash(int cash) => call(cash: cash);

  @override
  DriverHistory days(List<DriverDay> days) => call(days: days);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `DriverHistory(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// DriverHistory(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  DriverHistory call({
    Object? month = const $CopyWithPlaceholder(),
    Object? missions = const $CopyWithPlaceholder(),
    Object? cash = const $CopyWithPlaceholder(),
    Object? days = const $CopyWithPlaceholder(),
  }) {
    return DriverHistory(
      month: month == const $CopyWithPlaceholder() || month == null
          ? _value.month
          // ignore: cast_nullable_to_non_nullable
          : month as String,
      missions: missions == const $CopyWithPlaceholder() || missions == null
          ? _value.missions
          // ignore: cast_nullable_to_non_nullable
          : missions as int,
      cash: cash == const $CopyWithPlaceholder() || cash == null
          ? _value.cash
          // ignore: cast_nullable_to_non_nullable
          : cash as int,
      days: days == const $CopyWithPlaceholder() || days == null
          ? _value.days
          // ignore: cast_nullable_to_non_nullable
          : days as List<DriverDay>,
    );
  }
}

extension $DriverHistoryCopyWith on DriverHistory {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfDriverHistory.copyWith(...)` or `instanceOfDriverHistory.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$DriverHistoryCWProxy get copyWith => _$DriverHistoryCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DriverHistory _$DriverHistoryFromJson(Map<String, dynamic> json) =>
    $checkedCreate('DriverHistory', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['month', 'missions', 'cash', 'days'],
      );
      final val = DriverHistory(
        month: $checkedConvert('month', (v) => v as String),
        missions: $checkedConvert('missions', (v) => (v as num).toInt()),
        cash: $checkedConvert('cash', (v) => (v as num).toInt()),
        days: $checkedConvert(
          'days',
          (v) => (v as List<dynamic>)
              .map((e) => DriverDay.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$DriverHistoryToJson(DriverHistory instance) =>
    <String, dynamic>{
      'month': instance.month,
      'missions': instance.missions,
      'cash': instance.cash,
      'days': instance.days.map((e) => e.toJson()).toList(),
    };

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'driver_me.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$DriverMeCWProxy {
  DriverMe id(String id);

  DriverMe fullName(String fullName);

  DriverMe phone(String phone);

  DriverMe vehicle(String vehicle);

  DriverMe onDuty(bool onDuty);

  DriverMe cashLimit(int cashLimit);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `DriverMe(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// DriverMe(...).copyWith(id: 12, name: "My name")
  /// ```
  DriverMe call({
    String id,
    String fullName,
    String phone,
    String vehicle,
    bool onDuty,
    int cashLimit,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfDriverMe.copyWith(...)` or call `instanceOfDriverMe.copyWith.fieldName(value)` for a single field.
class _$DriverMeCWProxyImpl implements _$DriverMeCWProxy {
  const _$DriverMeCWProxyImpl(this._value);

  final DriverMe _value;

  @override
  DriverMe id(String id) => call(id: id);

  @override
  DriverMe fullName(String fullName) => call(fullName: fullName);

  @override
  DriverMe phone(String phone) => call(phone: phone);

  @override
  DriverMe vehicle(String vehicle) => call(vehicle: vehicle);

  @override
  DriverMe onDuty(bool onDuty) => call(onDuty: onDuty);

  @override
  DriverMe cashLimit(int cashLimit) => call(cashLimit: cashLimit);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `DriverMe(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// DriverMe(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  DriverMe call({
    Object? id = const $CopyWithPlaceholder(),
    Object? fullName = const $CopyWithPlaceholder(),
    Object? phone = const $CopyWithPlaceholder(),
    Object? vehicle = const $CopyWithPlaceholder(),
    Object? onDuty = const $CopyWithPlaceholder(),
    Object? cashLimit = const $CopyWithPlaceholder(),
  }) {
    return DriverMe(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      fullName: fullName == const $CopyWithPlaceholder() || fullName == null
          ? _value.fullName
          // ignore: cast_nullable_to_non_nullable
          : fullName as String,
      phone: phone == const $CopyWithPlaceholder() || phone == null
          ? _value.phone
          // ignore: cast_nullable_to_non_nullable
          : phone as String,
      vehicle: vehicle == const $CopyWithPlaceholder() || vehicle == null
          ? _value.vehicle
          // ignore: cast_nullable_to_non_nullable
          : vehicle as String,
      onDuty: onDuty == const $CopyWithPlaceholder() || onDuty == null
          ? _value.onDuty
          // ignore: cast_nullable_to_non_nullable
          : onDuty as bool,
      cashLimit: cashLimit == const $CopyWithPlaceholder() || cashLimit == null
          ? _value.cashLimit
          // ignore: cast_nullable_to_non_nullable
          : cashLimit as int,
    );
  }
}

extension $DriverMeCopyWith on DriverMe {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfDriverMe.copyWith(...)` or `instanceOfDriverMe.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$DriverMeCWProxy get copyWith => _$DriverMeCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DriverMe _$DriverMeFromJson(Map<String, dynamic> json) =>
    $checkedCreate('DriverMe', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'fullName',
          'phone',
          'vehicle',
          'onDuty',
          'cashLimit',
        ],
      );
      final val = DriverMe(
        id: $checkedConvert('id', (v) => v as String),
        fullName: $checkedConvert('fullName', (v) => v as String),
        phone: $checkedConvert('phone', (v) => v as String),
        vehicle: $checkedConvert('vehicle', (v) => v as String),
        onDuty: $checkedConvert('onDuty', (v) => v as bool),
        cashLimit: $checkedConvert('cashLimit', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$DriverMeToJson(DriverMe instance) => <String, dynamic>{
  'id': instance.id,
  'fullName': instance.fullName,
  'phone': instance.phone,
  'vehicle': instance.vehicle,
  'onDuty': instance.onDuty,
  'cashLimit': instance.cashLimit,
};

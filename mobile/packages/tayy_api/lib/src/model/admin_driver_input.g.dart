// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_driver_input.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminDriverInputCWProxy {
  AdminDriverInput fullName(String fullName);

  AdminDriverInput phone(String phone);

  AdminDriverInput vehicle(String vehicle);

  AdminDriverInput plate(String? plate);

  AdminDriverInput zoneIds(List<String> zoneIds);

  AdminDriverInput cashLimit(int? cashLimit);

  AdminDriverInput status(AdminDriverInputStatusEnum? status);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminDriverInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminDriverInput(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminDriverInput call({
    String fullName,
    String phone,
    String vehicle,
    String? plate,
    List<String> zoneIds,
    int? cashLimit,
    AdminDriverInputStatusEnum? status,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminDriverInput.copyWith(...)` or call `instanceOfAdminDriverInput.copyWith.fieldName(value)` for a single field.
class _$AdminDriverInputCWProxyImpl implements _$AdminDriverInputCWProxy {
  const _$AdminDriverInputCWProxyImpl(this._value);

  final AdminDriverInput _value;

  @override
  AdminDriverInput fullName(String fullName) => call(fullName: fullName);

  @override
  AdminDriverInput phone(String phone) => call(phone: phone);

  @override
  AdminDriverInput vehicle(String vehicle) => call(vehicle: vehicle);

  @override
  AdminDriverInput plate(String? plate) => call(plate: plate);

  @override
  AdminDriverInput zoneIds(List<String> zoneIds) => call(zoneIds: zoneIds);

  @override
  AdminDriverInput cashLimit(int? cashLimit) => call(cashLimit: cashLimit);

  @override
  AdminDriverInput status(AdminDriverInputStatusEnum? status) =>
      call(status: status);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminDriverInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminDriverInput(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminDriverInput call({
    Object? fullName = const $CopyWithPlaceholder(),
    Object? phone = const $CopyWithPlaceholder(),
    Object? vehicle = const $CopyWithPlaceholder(),
    Object? plate = const $CopyWithPlaceholder(),
    Object? zoneIds = const $CopyWithPlaceholder(),
    Object? cashLimit = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
  }) {
    return AdminDriverInput(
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
      plate: plate == const $CopyWithPlaceholder()
          ? _value.plate
          // ignore: cast_nullable_to_non_nullable
          : plate as String?,
      zoneIds: zoneIds == const $CopyWithPlaceholder() || zoneIds == null
          ? _value.zoneIds
          // ignore: cast_nullable_to_non_nullable
          : zoneIds as List<String>,
      cashLimit: cashLimit == const $CopyWithPlaceholder()
          ? _value.cashLimit
          // ignore: cast_nullable_to_non_nullable
          : cashLimit as int?,
      status: status == const $CopyWithPlaceholder()
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as AdminDriverInputStatusEnum?,
    );
  }
}

extension $AdminDriverInputCopyWith on AdminDriverInput {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminDriverInput.copyWith(...)` or `instanceOfAdminDriverInput.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminDriverInputCWProxy get copyWith => _$AdminDriverInputCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminDriverInput _$AdminDriverInputFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AdminDriverInput', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['fullName', 'phone', 'vehicle', 'zoneIds'],
      );
      final val = AdminDriverInput(
        fullName: $checkedConvert('fullName', (v) => v as String),
        phone: $checkedConvert('phone', (v) => v as String),
        vehicle: $checkedConvert('vehicle', (v) => v as String),
        plate: $checkedConvert('plate', (v) => v as String?),
        zoneIds: $checkedConvert(
          'zoneIds',
          (v) => (v as List<dynamic>).map((e) => e as String).toList(),
        ),
        cashLimit: $checkedConvert('cashLimit', (v) => (v as num?)?.toInt()),
        status: $checkedConvert(
          'status',
          (v) => $enumDecodeNullable(
            _$AdminDriverInputStatusEnumEnumMap,
            v,
            unknownValue: AdminDriverInputStatusEnum.unknownDefaultOpenApi,
          ),
        ),
      );
      return val;
    });

Map<String, dynamic> _$AdminDriverInputToJson(AdminDriverInput instance) =>
    <String, dynamic>{
      'fullName': instance.fullName,
      'phone': instance.phone,
      'vehicle': instance.vehicle,
      'plate': ?instance.plate,
      'zoneIds': instance.zoneIds,
      'cashLimit': ?instance.cashLimit,
      'status': ?_$AdminDriverInputStatusEnumEnumMap[instance.status],
    };

const _$AdminDriverInputStatusEnumEnumMap = {
  AdminDriverInputStatusEnum.active: 'active',
  AdminDriverInputStatusEnum.blocked: 'blocked',
  AdminDriverInputStatusEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};

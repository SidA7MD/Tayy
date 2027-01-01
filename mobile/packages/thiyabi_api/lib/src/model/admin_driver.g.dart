// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_driver.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminDriverCWProxy {
  AdminDriver id(String id);

  AdminDriver fullName(String fullName);

  AdminDriver phone(String phone);

  AdminDriver vehicle(String vehicle);

  AdminDriver plate(String? plate);

  AdminDriver zones(List<Zone> zones);

  AdminDriver onDuty(bool onDuty);

  AdminDriver cashOnHand(int cashOnHand);

  AdminDriver cashLimit(int cashLimit);

  AdminDriver status(AdminDriverStatusEnum status);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminDriver(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminDriver(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminDriver call({
    String id,
    String fullName,
    String phone,
    String vehicle,
    String? plate,
    List<Zone> zones,
    bool onDuty,
    int cashOnHand,
    int cashLimit,
    AdminDriverStatusEnum status,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminDriver.copyWith(...)` or call `instanceOfAdminDriver.copyWith.fieldName(value)` for a single field.
class _$AdminDriverCWProxyImpl implements _$AdminDriverCWProxy {
  const _$AdminDriverCWProxyImpl(this._value);

  final AdminDriver _value;

  @override
  AdminDriver id(String id) => call(id: id);

  @override
  AdminDriver fullName(String fullName) => call(fullName: fullName);

  @override
  AdminDriver phone(String phone) => call(phone: phone);

  @override
  AdminDriver vehicle(String vehicle) => call(vehicle: vehicle);

  @override
  AdminDriver plate(String? plate) => call(plate: plate);

  @override
  AdminDriver zones(List<Zone> zones) => call(zones: zones);

  @override
  AdminDriver onDuty(bool onDuty) => call(onDuty: onDuty);

  @override
  AdminDriver cashOnHand(int cashOnHand) => call(cashOnHand: cashOnHand);

  @override
  AdminDriver cashLimit(int cashLimit) => call(cashLimit: cashLimit);

  @override
  AdminDriver status(AdminDriverStatusEnum status) => call(status: status);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminDriver(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminDriver(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminDriver call({
    Object? id = const $CopyWithPlaceholder(),
    Object? fullName = const $CopyWithPlaceholder(),
    Object? phone = const $CopyWithPlaceholder(),
    Object? vehicle = const $CopyWithPlaceholder(),
    Object? plate = const $CopyWithPlaceholder(),
    Object? zones = const $CopyWithPlaceholder(),
    Object? onDuty = const $CopyWithPlaceholder(),
    Object? cashOnHand = const $CopyWithPlaceholder(),
    Object? cashLimit = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
  }) {
    return AdminDriver(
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
      plate: plate == const $CopyWithPlaceholder()
          ? _value.plate
          // ignore: cast_nullable_to_non_nullable
          : plate as String?,
      zones: zones == const $CopyWithPlaceholder() || zones == null
          ? _value.zones
          // ignore: cast_nullable_to_non_nullable
          : zones as List<Zone>,
      onDuty: onDuty == const $CopyWithPlaceholder() || onDuty == null
          ? _value.onDuty
          // ignore: cast_nullable_to_non_nullable
          : onDuty as bool,
      cashOnHand:
          cashOnHand == const $CopyWithPlaceholder() || cashOnHand == null
          ? _value.cashOnHand
          // ignore: cast_nullable_to_non_nullable
          : cashOnHand as int,
      cashLimit: cashLimit == const $CopyWithPlaceholder() || cashLimit == null
          ? _value.cashLimit
          // ignore: cast_nullable_to_non_nullable
          : cashLimit as int,
      status: status == const $CopyWithPlaceholder() || status == null
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as AdminDriverStatusEnum,
    );
  }
}

extension $AdminDriverCopyWith on AdminDriver {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminDriver.copyWith(...)` or `instanceOfAdminDriver.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminDriverCWProxy get copyWith => _$AdminDriverCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminDriver _$AdminDriverFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AdminDriver', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'fullName',
          'phone',
          'vehicle',
          'plate',
          'zones',
          'onDuty',
          'cashOnHand',
          'cashLimit',
          'status',
        ],
      );
      final val = AdminDriver(
        id: $checkedConvert('id', (v) => v as String),
        fullName: $checkedConvert('fullName', (v) => v as String),
        phone: $checkedConvert('phone', (v) => v as String),
        vehicle: $checkedConvert('vehicle', (v) => v as String),
        plate: $checkedConvert('plate', (v) => v as String?),
        zones: $checkedConvert(
          'zones',
          (v) => (v as List<dynamic>)
              .map((e) => Zone.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        onDuty: $checkedConvert('onDuty', (v) => v as bool),
        cashOnHand: $checkedConvert('cashOnHand', (v) => (v as num).toInt()),
        cashLimit: $checkedConvert('cashLimit', (v) => (v as num).toInt()),
        status: $checkedConvert(
          'status',
          (v) => $enumDecode(
            _$AdminDriverStatusEnumEnumMap,
            v,
            unknownValue: AdminDriverStatusEnum.unknownDefaultOpenApi,
          ),
        ),
      );
      return val;
    });

Map<String, dynamic> _$AdminDriverToJson(AdminDriver instance) =>
    <String, dynamic>{
      'id': instance.id,
      'fullName': instance.fullName,
      'phone': instance.phone,
      'vehicle': instance.vehicle,
      'plate': instance.plate,
      'zones': instance.zones.map((e) => e.toJson()).toList(),
      'onDuty': instance.onDuty,
      'cashOnHand': instance.cashOnHand,
      'cashLimit': instance.cashLimit,
      'status': _$AdminDriverStatusEnumEnumMap[instance.status]!,
    };

const _$AdminDriverStatusEnumEnumMap = {
  AdminDriverStatusEnum.active: 'active',
  AdminDriverStatusEnum.blocked: 'blocked',
  AdminDriverStatusEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};

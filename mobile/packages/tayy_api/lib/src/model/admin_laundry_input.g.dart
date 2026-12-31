// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_laundry_input.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminLaundryInputCWProxy {
  AdminLaundryInput name(Name name);

  AdminLaundryInput phone(String phone);

  AdminLaundryInput addressLine(String addressLine);

  AdminLaundryInput location(Point location);

  AdminLaundryInput dailyCapacity(int dailyCapacity);

  AdminLaundryInput contractSignedOn(DateTime? contractSignedOn);

  AdminLaundryInput payoutPhone(String? payoutPhone);

  AdminLaundryInput status(AdminLaundryInputStatusEnum? status);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminLaundryInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminLaundryInput(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminLaundryInput call({
    Name name,
    String phone,
    String addressLine,
    Point location,
    int dailyCapacity,
    DateTime? contractSignedOn,
    String? payoutPhone,
    AdminLaundryInputStatusEnum? status,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminLaundryInput.copyWith(...)` or call `instanceOfAdminLaundryInput.copyWith.fieldName(value)` for a single field.
class _$AdminLaundryInputCWProxyImpl implements _$AdminLaundryInputCWProxy {
  const _$AdminLaundryInputCWProxyImpl(this._value);

  final AdminLaundryInput _value;

  @override
  AdminLaundryInput name(Name name) => call(name: name);

  @override
  AdminLaundryInput phone(String phone) => call(phone: phone);

  @override
  AdminLaundryInput addressLine(String addressLine) =>
      call(addressLine: addressLine);

  @override
  AdminLaundryInput location(Point location) => call(location: location);

  @override
  AdminLaundryInput dailyCapacity(int dailyCapacity) =>
      call(dailyCapacity: dailyCapacity);

  @override
  AdminLaundryInput contractSignedOn(DateTime? contractSignedOn) =>
      call(contractSignedOn: contractSignedOn);

  @override
  AdminLaundryInput payoutPhone(String? payoutPhone) =>
      call(payoutPhone: payoutPhone);

  @override
  AdminLaundryInput status(AdminLaundryInputStatusEnum? status) =>
      call(status: status);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminLaundryInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminLaundryInput(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminLaundryInput call({
    Object? name = const $CopyWithPlaceholder(),
    Object? phone = const $CopyWithPlaceholder(),
    Object? addressLine = const $CopyWithPlaceholder(),
    Object? location = const $CopyWithPlaceholder(),
    Object? dailyCapacity = const $CopyWithPlaceholder(),
    Object? contractSignedOn = const $CopyWithPlaceholder(),
    Object? payoutPhone = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
  }) {
    return AdminLaundryInput(
      name: name == const $CopyWithPlaceholder() || name == null
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as Name,
      phone: phone == const $CopyWithPlaceholder() || phone == null
          ? _value.phone
          // ignore: cast_nullable_to_non_nullable
          : phone as String,
      addressLine:
          addressLine == const $CopyWithPlaceholder() || addressLine == null
          ? _value.addressLine
          // ignore: cast_nullable_to_non_nullable
          : addressLine as String,
      location: location == const $CopyWithPlaceholder() || location == null
          ? _value.location
          // ignore: cast_nullable_to_non_nullable
          : location as Point,
      dailyCapacity:
          dailyCapacity == const $CopyWithPlaceholder() || dailyCapacity == null
          ? _value.dailyCapacity
          // ignore: cast_nullable_to_non_nullable
          : dailyCapacity as int,
      contractSignedOn: contractSignedOn == const $CopyWithPlaceholder()
          ? _value.contractSignedOn
          // ignore: cast_nullable_to_non_nullable
          : contractSignedOn as DateTime?,
      payoutPhone: payoutPhone == const $CopyWithPlaceholder()
          ? _value.payoutPhone
          // ignore: cast_nullable_to_non_nullable
          : payoutPhone as String?,
      status: status == const $CopyWithPlaceholder()
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as AdminLaundryInputStatusEnum?,
    );
  }
}

extension $AdminLaundryInputCopyWith on AdminLaundryInput {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminLaundryInput.copyWith(...)` or `instanceOfAdminLaundryInput.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminLaundryInputCWProxy get copyWith =>
      _$AdminLaundryInputCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminLaundryInput _$AdminLaundryInputFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AdminLaundryInput', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'name',
          'phone',
          'addressLine',
          'location',
          'dailyCapacity',
        ],
      );
      final val = AdminLaundryInput(
        name: $checkedConvert(
          'name',
          (v) => Name.fromJson(v as Map<String, dynamic>),
        ),
        phone: $checkedConvert('phone', (v) => v as String),
        addressLine: $checkedConvert('addressLine', (v) => v as String),
        location: $checkedConvert(
          'location',
          (v) => Point.fromJson(v as Map<String, dynamic>),
        ),
        dailyCapacity: $checkedConvert(
          'dailyCapacity',
          (v) => (v as num).toInt(),
        ),
        contractSignedOn: $checkedConvert(
          'contractSignedOn',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
        payoutPhone: $checkedConvert('payoutPhone', (v) => v as String?),
        status: $checkedConvert(
          'status',
          (v) => $enumDecodeNullable(
            _$AdminLaundryInputStatusEnumEnumMap,
            v,
            unknownValue: AdminLaundryInputStatusEnum.unknownDefaultOpenApi,
          ),
        ),
      );
      return val;
    });

Map<String, dynamic> _$AdminLaundryInputToJson(AdminLaundryInput instance) =>
    <String, dynamic>{
      'name': instance.name.toJson(),
      'phone': instance.phone,
      'addressLine': instance.addressLine,
      'location': instance.location.toJson(),
      'dailyCapacity': instance.dailyCapacity,
      'contractSignedOn': ?instance.contractSignedOn?.toIso8601String(),
      'payoutPhone': ?instance.payoutPhone,
      'status': ?_$AdminLaundryInputStatusEnumEnumMap[instance.status],
    };

const _$AdminLaundryInputStatusEnumEnumMap = {
  AdminLaundryInputStatusEnum.active: 'active',
  AdminLaundryInputStatusEnum.paused: 'paused',
  AdminLaundryInputStatusEnum.ended: 'ended',
  AdminLaundryInputStatusEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};

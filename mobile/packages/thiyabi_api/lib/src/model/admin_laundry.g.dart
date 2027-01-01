// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_laundry.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminLaundryCWProxy {
  AdminLaundry id(String id);

  AdminLaundry name(Name name);

  AdminLaundry phone(String phone);

  AdminLaundry addressLine(String addressLine);

  AdminLaundry location(Point location);

  AdminLaundry dailyCapacity(int dailyCapacity);

  AdminLaundry load(int load);

  AdminLaundry acceptingJobs(bool acceptingJobs);

  AdminLaundry contractSignedOn(DateTime? contractSignedOn);

  AdminLaundry payoutPhone(String? payoutPhone);

  AdminLaundry status(AdminLaundryStatusEnum status);

  AdminLaundry owed(int owed);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminLaundry(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminLaundry(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminLaundry call({
    String id,
    Name name,
    String phone,
    String addressLine,
    Point location,
    int dailyCapacity,
    int load,
    bool acceptingJobs,
    DateTime? contractSignedOn,
    String? payoutPhone,
    AdminLaundryStatusEnum status,
    int owed,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminLaundry.copyWith(...)` or call `instanceOfAdminLaundry.copyWith.fieldName(value)` for a single field.
class _$AdminLaundryCWProxyImpl implements _$AdminLaundryCWProxy {
  const _$AdminLaundryCWProxyImpl(this._value);

  final AdminLaundry _value;

  @override
  AdminLaundry id(String id) => call(id: id);

  @override
  AdminLaundry name(Name name) => call(name: name);

  @override
  AdminLaundry phone(String phone) => call(phone: phone);

  @override
  AdminLaundry addressLine(String addressLine) =>
      call(addressLine: addressLine);

  @override
  AdminLaundry location(Point location) => call(location: location);

  @override
  AdminLaundry dailyCapacity(int dailyCapacity) =>
      call(dailyCapacity: dailyCapacity);

  @override
  AdminLaundry load(int load) => call(load: load);

  @override
  AdminLaundry acceptingJobs(bool acceptingJobs) =>
      call(acceptingJobs: acceptingJobs);

  @override
  AdminLaundry contractSignedOn(DateTime? contractSignedOn) =>
      call(contractSignedOn: contractSignedOn);

  @override
  AdminLaundry payoutPhone(String? payoutPhone) =>
      call(payoutPhone: payoutPhone);

  @override
  AdminLaundry status(AdminLaundryStatusEnum status) => call(status: status);

  @override
  AdminLaundry owed(int owed) => call(owed: owed);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminLaundry(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminLaundry(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminLaundry call({
    Object? id = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? phone = const $CopyWithPlaceholder(),
    Object? addressLine = const $CopyWithPlaceholder(),
    Object? location = const $CopyWithPlaceholder(),
    Object? dailyCapacity = const $CopyWithPlaceholder(),
    Object? load = const $CopyWithPlaceholder(),
    Object? acceptingJobs = const $CopyWithPlaceholder(),
    Object? contractSignedOn = const $CopyWithPlaceholder(),
    Object? payoutPhone = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? owed = const $CopyWithPlaceholder(),
  }) {
    return AdminLaundry(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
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
      load: load == const $CopyWithPlaceholder() || load == null
          ? _value.load
          // ignore: cast_nullable_to_non_nullable
          : load as int,
      acceptingJobs:
          acceptingJobs == const $CopyWithPlaceholder() || acceptingJobs == null
          ? _value.acceptingJobs
          // ignore: cast_nullable_to_non_nullable
          : acceptingJobs as bool,
      contractSignedOn: contractSignedOn == const $CopyWithPlaceholder()
          ? _value.contractSignedOn
          // ignore: cast_nullable_to_non_nullable
          : contractSignedOn as DateTime?,
      payoutPhone: payoutPhone == const $CopyWithPlaceholder()
          ? _value.payoutPhone
          // ignore: cast_nullable_to_non_nullable
          : payoutPhone as String?,
      status: status == const $CopyWithPlaceholder() || status == null
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as AdminLaundryStatusEnum,
      owed: owed == const $CopyWithPlaceholder() || owed == null
          ? _value.owed
          // ignore: cast_nullable_to_non_nullable
          : owed as int,
    );
  }
}

extension $AdminLaundryCopyWith on AdminLaundry {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminLaundry.copyWith(...)` or `instanceOfAdminLaundry.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminLaundryCWProxy get copyWith => _$AdminLaundryCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminLaundry _$AdminLaundryFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AdminLaundry', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'name',
          'phone',
          'addressLine',
          'location',
          'dailyCapacity',
          'load',
          'acceptingJobs',
          'contractSignedOn',
          'payoutPhone',
          'status',
          'owed',
        ],
      );
      final val = AdminLaundry(
        id: $checkedConvert('id', (v) => v as String),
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
        load: $checkedConvert('load', (v) => (v as num).toInt()),
        acceptingJobs: $checkedConvert('acceptingJobs', (v) => v as bool),
        contractSignedOn: $checkedConvert(
          'contractSignedOn',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
        payoutPhone: $checkedConvert('payoutPhone', (v) => v as String?),
        status: $checkedConvert(
          'status',
          (v) => $enumDecode(
            _$AdminLaundryStatusEnumEnumMap,
            v,
            unknownValue: AdminLaundryStatusEnum.unknownDefaultOpenApi,
          ),
        ),
        owed: $checkedConvert('owed', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$AdminLaundryToJson(AdminLaundry instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name.toJson(),
      'phone': instance.phone,
      'addressLine': instance.addressLine,
      'location': instance.location.toJson(),
      'dailyCapacity': instance.dailyCapacity,
      'load': instance.load,
      'acceptingJobs': instance.acceptingJobs,
      'contractSignedOn': instance.contractSignedOn?.toIso8601String(),
      'payoutPhone': instance.payoutPhone,
      'status': _$AdminLaundryStatusEnumEnumMap[instance.status]!,
      'owed': instance.owed,
    };

const _$AdminLaundryStatusEnumEnumMap = {
  AdminLaundryStatusEnum.active: 'active',
  AdminLaundryStatusEnum.paused: 'paused',
  AdminLaundryStatusEnum.ended: 'ended',
  AdminLaundryStatusEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};

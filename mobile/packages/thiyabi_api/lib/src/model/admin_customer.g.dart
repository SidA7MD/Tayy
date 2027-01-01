// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_customer.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminCustomerCWProxy {
  AdminCustomer id(String id);

  AdminCustomer fullName(String fullName);

  AdminCustomer phone(String phone);

  AdminCustomer zone(String zone);

  AdminCustomer orders(int orders);

  AdminCustomer spent(int spent);

  AdminCustomer openIssues(int openIssues);

  AdminCustomer status(AdminCustomerStatusEnum status);

  AdminCustomer createdAt(DateTime createdAt);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminCustomer(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminCustomer(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminCustomer call({
    String id,
    String fullName,
    String phone,
    String zone,
    int orders,
    int spent,
    int openIssues,
    AdminCustomerStatusEnum status,
    DateTime createdAt,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminCustomer.copyWith(...)` or call `instanceOfAdminCustomer.copyWith.fieldName(value)` for a single field.
class _$AdminCustomerCWProxyImpl implements _$AdminCustomerCWProxy {
  const _$AdminCustomerCWProxyImpl(this._value);

  final AdminCustomer _value;

  @override
  AdminCustomer id(String id) => call(id: id);

  @override
  AdminCustomer fullName(String fullName) => call(fullName: fullName);

  @override
  AdminCustomer phone(String phone) => call(phone: phone);

  @override
  AdminCustomer zone(String zone) => call(zone: zone);

  @override
  AdminCustomer orders(int orders) => call(orders: orders);

  @override
  AdminCustomer spent(int spent) => call(spent: spent);

  @override
  AdminCustomer openIssues(int openIssues) => call(openIssues: openIssues);

  @override
  AdminCustomer status(AdminCustomerStatusEnum status) => call(status: status);

  @override
  AdminCustomer createdAt(DateTime createdAt) => call(createdAt: createdAt);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminCustomer(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminCustomer(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminCustomer call({
    Object? id = const $CopyWithPlaceholder(),
    Object? fullName = const $CopyWithPlaceholder(),
    Object? phone = const $CopyWithPlaceholder(),
    Object? zone = const $CopyWithPlaceholder(),
    Object? orders = const $CopyWithPlaceholder(),
    Object? spent = const $CopyWithPlaceholder(),
    Object? openIssues = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
  }) {
    return AdminCustomer(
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
      zone: zone == const $CopyWithPlaceholder() || zone == null
          ? _value.zone
          // ignore: cast_nullable_to_non_nullable
          : zone as String,
      orders: orders == const $CopyWithPlaceholder() || orders == null
          ? _value.orders
          // ignore: cast_nullable_to_non_nullable
          : orders as int,
      spent: spent == const $CopyWithPlaceholder() || spent == null
          ? _value.spent
          // ignore: cast_nullable_to_non_nullable
          : spent as int,
      openIssues:
          openIssues == const $CopyWithPlaceholder() || openIssues == null
          ? _value.openIssues
          // ignore: cast_nullable_to_non_nullable
          : openIssues as int,
      status: status == const $CopyWithPlaceholder() || status == null
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as AdminCustomerStatusEnum,
      createdAt: createdAt == const $CopyWithPlaceholder() || createdAt == null
          ? _value.createdAt
          // ignore: cast_nullable_to_non_nullable
          : createdAt as DateTime,
    );
  }
}

extension $AdminCustomerCopyWith on AdminCustomer {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminCustomer.copyWith(...)` or `instanceOfAdminCustomer.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminCustomerCWProxy get copyWith => _$AdminCustomerCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminCustomer _$AdminCustomerFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AdminCustomer', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'fullName',
          'phone',
          'zone',
          'orders',
          'spent',
          'openIssues',
          'status',
          'createdAt',
        ],
      );
      final val = AdminCustomer(
        id: $checkedConvert('id', (v) => v as String),
        fullName: $checkedConvert('fullName', (v) => v as String),
        phone: $checkedConvert('phone', (v) => v as String),
        zone: $checkedConvert('zone', (v) => v as String),
        orders: $checkedConvert('orders', (v) => (v as num).toInt()),
        spent: $checkedConvert('spent', (v) => (v as num).toInt()),
        openIssues: $checkedConvert('openIssues', (v) => (v as num).toInt()),
        status: $checkedConvert(
          'status',
          (v) => $enumDecode(
            _$AdminCustomerStatusEnumEnumMap,
            v,
            unknownValue: AdminCustomerStatusEnum.unknownDefaultOpenApi,
          ),
        ),
        createdAt: $checkedConvert(
          'createdAt',
          (v) => DateTime.parse(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$AdminCustomerToJson(AdminCustomer instance) =>
    <String, dynamic>{
      'id': instance.id,
      'fullName': instance.fullName,
      'phone': instance.phone,
      'zone': instance.zone,
      'orders': instance.orders,
      'spent': instance.spent,
      'openIssues': instance.openIssues,
      'status': _$AdminCustomerStatusEnumEnumMap[instance.status]!,
      'createdAt': instance.createdAt.toIso8601String(),
    };

const _$AdminCustomerStatusEnumEnumMap = {
  AdminCustomerStatusEnum.active: 'active',
  AdminCustomerStatusEnum.blocked: 'blocked',
  AdminCustomerStatusEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};

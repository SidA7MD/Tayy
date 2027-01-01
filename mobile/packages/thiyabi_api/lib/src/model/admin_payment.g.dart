// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_payment.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminPaymentCWProxy {
  AdminPayment id(String id);

  AdminPayment orderCode(String orderCode);

  AdminPayment customer(String customer);

  AdminPayment method(AdminPaymentMethodEnum method);

  AdminPayment channel(AdminPaymentChannelEnum channel);

  AdminPayment amount(int amount);

  AdminPayment reference(String? reference);

  AdminPayment status(String status);

  AdminPayment createdAt(DateTime createdAt);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminPayment(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminPayment(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminPayment call({
    String id,
    String orderCode,
    String customer,
    AdminPaymentMethodEnum method,
    AdminPaymentChannelEnum channel,
    int amount,
    String? reference,
    String status,
    DateTime createdAt,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminPayment.copyWith(...)` or call `instanceOfAdminPayment.copyWith.fieldName(value)` for a single field.
class _$AdminPaymentCWProxyImpl implements _$AdminPaymentCWProxy {
  const _$AdminPaymentCWProxyImpl(this._value);

  final AdminPayment _value;

  @override
  AdminPayment id(String id) => call(id: id);

  @override
  AdminPayment orderCode(String orderCode) => call(orderCode: orderCode);

  @override
  AdminPayment customer(String customer) => call(customer: customer);

  @override
  AdminPayment method(AdminPaymentMethodEnum method) => call(method: method);

  @override
  AdminPayment channel(AdminPaymentChannelEnum channel) =>
      call(channel: channel);

  @override
  AdminPayment amount(int amount) => call(amount: amount);

  @override
  AdminPayment reference(String? reference) => call(reference: reference);

  @override
  AdminPayment status(String status) => call(status: status);

  @override
  AdminPayment createdAt(DateTime createdAt) => call(createdAt: createdAt);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminPayment(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminPayment(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminPayment call({
    Object? id = const $CopyWithPlaceholder(),
    Object? orderCode = const $CopyWithPlaceholder(),
    Object? customer = const $CopyWithPlaceholder(),
    Object? method = const $CopyWithPlaceholder(),
    Object? channel = const $CopyWithPlaceholder(),
    Object? amount = const $CopyWithPlaceholder(),
    Object? reference = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
  }) {
    return AdminPayment(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      orderCode: orderCode == const $CopyWithPlaceholder() || orderCode == null
          ? _value.orderCode
          // ignore: cast_nullable_to_non_nullable
          : orderCode as String,
      customer: customer == const $CopyWithPlaceholder() || customer == null
          ? _value.customer
          // ignore: cast_nullable_to_non_nullable
          : customer as String,
      method: method == const $CopyWithPlaceholder() || method == null
          ? _value.method
          // ignore: cast_nullable_to_non_nullable
          : method as AdminPaymentMethodEnum,
      channel: channel == const $CopyWithPlaceholder() || channel == null
          ? _value.channel
          // ignore: cast_nullable_to_non_nullable
          : channel as AdminPaymentChannelEnum,
      amount: amount == const $CopyWithPlaceholder() || amount == null
          ? _value.amount
          // ignore: cast_nullable_to_non_nullable
          : amount as int,
      reference: reference == const $CopyWithPlaceholder()
          ? _value.reference
          // ignore: cast_nullable_to_non_nullable
          : reference as String?,
      status: status == const $CopyWithPlaceholder() || status == null
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as String,
      createdAt: createdAt == const $CopyWithPlaceholder() || createdAt == null
          ? _value.createdAt
          // ignore: cast_nullable_to_non_nullable
          : createdAt as DateTime,
    );
  }
}

extension $AdminPaymentCopyWith on AdminPayment {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminPayment.copyWith(...)` or `instanceOfAdminPayment.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminPaymentCWProxy get copyWith => _$AdminPaymentCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminPayment _$AdminPaymentFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AdminPayment', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'orderCode',
          'customer',
          'method',
          'channel',
          'amount',
          'reference',
          'status',
          'createdAt',
        ],
      );
      final val = AdminPayment(
        id: $checkedConvert('id', (v) => v as String),
        orderCode: $checkedConvert('orderCode', (v) => v as String),
        customer: $checkedConvert('customer', (v) => v as String),
        method: $checkedConvert(
          'method',
          (v) => $enumDecode(
            _$AdminPaymentMethodEnumEnumMap,
            v,
            unknownValue: AdminPaymentMethodEnum.unknownDefaultOpenApi,
          ),
        ),
        channel: $checkedConvert(
          'channel',
          (v) => $enumDecode(
            _$AdminPaymentChannelEnumEnumMap,
            v,
            unknownValue: AdminPaymentChannelEnum.unknownDefaultOpenApi,
          ),
        ),
        amount: $checkedConvert('amount', (v) => (v as num).toInt()),
        reference: $checkedConvert('reference', (v) => v as String?),
        status: $checkedConvert('status', (v) => v as String),
        createdAt: $checkedConvert(
          'createdAt',
          (v) => DateTime.parse(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$AdminPaymentToJson(AdminPayment instance) =>
    <String, dynamic>{
      'id': instance.id,
      'orderCode': instance.orderCode,
      'customer': instance.customer,
      'method': _$AdminPaymentMethodEnumEnumMap[instance.method]!,
      'channel': _$AdminPaymentChannelEnumEnumMap[instance.channel]!,
      'amount': instance.amount,
      'reference': instance.reference,
      'status': instance.status,
      'createdAt': instance.createdAt.toIso8601String(),
    };

const _$AdminPaymentMethodEnumEnumMap = {
  AdminPaymentMethodEnum.cash: 'cash',
  AdminPaymentMethodEnum.bankily: 'bankily',
  AdminPaymentMethodEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};

const _$AdminPaymentChannelEnumEnumMap = {
  AdminPaymentChannelEnum.door: 'door',
  AdminPaymentChannelEnum.inApp: 'in_app',
  AdminPaymentChannelEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};

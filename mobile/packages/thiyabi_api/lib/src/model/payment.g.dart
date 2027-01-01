// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payment.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PaymentCWProxy {
  Payment id(String id);

  Payment method(PaymentMethodEnum method);

  Payment amount(int amount);

  Payment status(PaymentStatusEnum status);

  Payment reference(String? reference);

  Payment failureCode(String? failureCode);

  Payment createdAt(DateTime createdAt);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Payment(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Payment(...).copyWith(id: 12, name: "My name")
  /// ```
  Payment call({
    String id,
    PaymentMethodEnum method,
    int amount,
    PaymentStatusEnum status,
    String? reference,
    String? failureCode,
    DateTime createdAt,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfPayment.copyWith(...)` or call `instanceOfPayment.copyWith.fieldName(value)` for a single field.
class _$PaymentCWProxyImpl implements _$PaymentCWProxy {
  const _$PaymentCWProxyImpl(this._value);

  final Payment _value;

  @override
  Payment id(String id) => call(id: id);

  @override
  Payment method(PaymentMethodEnum method) => call(method: method);

  @override
  Payment amount(int amount) => call(amount: amount);

  @override
  Payment status(PaymentStatusEnum status) => call(status: status);

  @override
  Payment reference(String? reference) => call(reference: reference);

  @override
  Payment failureCode(String? failureCode) => call(failureCode: failureCode);

  @override
  Payment createdAt(DateTime createdAt) => call(createdAt: createdAt);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Payment(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Payment(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  Payment call({
    Object? id = const $CopyWithPlaceholder(),
    Object? method = const $CopyWithPlaceholder(),
    Object? amount = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? reference = const $CopyWithPlaceholder(),
    Object? failureCode = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
  }) {
    return Payment(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      method: method == const $CopyWithPlaceholder() || method == null
          ? _value.method
          // ignore: cast_nullable_to_non_nullable
          : method as PaymentMethodEnum,
      amount: amount == const $CopyWithPlaceholder() || amount == null
          ? _value.amount
          // ignore: cast_nullable_to_non_nullable
          : amount as int,
      status: status == const $CopyWithPlaceholder() || status == null
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as PaymentStatusEnum,
      reference: reference == const $CopyWithPlaceholder()
          ? _value.reference
          // ignore: cast_nullable_to_non_nullable
          : reference as String?,
      failureCode: failureCode == const $CopyWithPlaceholder()
          ? _value.failureCode
          // ignore: cast_nullable_to_non_nullable
          : failureCode as String?,
      createdAt: createdAt == const $CopyWithPlaceholder() || createdAt == null
          ? _value.createdAt
          // ignore: cast_nullable_to_non_nullable
          : createdAt as DateTime,
    );
  }
}

extension $PaymentCopyWith on Payment {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfPayment.copyWith(...)` or `instanceOfPayment.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PaymentCWProxy get copyWith => _$PaymentCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Payment _$PaymentFromJson(Map<String, dynamic> json) =>
    $checkedCreate('Payment', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'method',
          'amount',
          'status',
          'reference',
          'failureCode',
          'createdAt',
        ],
      );
      final val = Payment(
        id: $checkedConvert('id', (v) => v as String),
        method: $checkedConvert(
          'method',
          (v) => $enumDecode(
            _$PaymentMethodEnumEnumMap,
            v,
            unknownValue: PaymentMethodEnum.unknownDefaultOpenApi,
          ),
        ),
        amount: $checkedConvert('amount', (v) => (v as num).toInt()),
        status: $checkedConvert(
          'status',
          (v) => $enumDecode(
            _$PaymentStatusEnumEnumMap,
            v,
            unknownValue: PaymentStatusEnum.unknownDefaultOpenApi,
          ),
        ),
        reference: $checkedConvert('reference', (v) => v as String?),
        failureCode: $checkedConvert('failureCode', (v) => v as String?),
        createdAt: $checkedConvert(
          'createdAt',
          (v) => DateTime.parse(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$PaymentToJson(Payment instance) => <String, dynamic>{
  'id': instance.id,
  'method': _$PaymentMethodEnumEnumMap[instance.method]!,
  'amount': instance.amount,
  'status': _$PaymentStatusEnumEnumMap[instance.status]!,
  'reference': instance.reference,
  'failureCode': instance.failureCode,
  'createdAt': instance.createdAt.toIso8601String(),
};

const _$PaymentMethodEnumEnumMap = {
  PaymentMethodEnum.cash: 'cash',
  PaymentMethodEnum.bankily: 'bankily',
  PaymentMethodEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};

const _$PaymentStatusEnumEnumMap = {
  PaymentStatusEnum.pending: 'pending',
  PaymentStatusEnum.confirmed: 'confirmed',
  PaymentStatusEnum.failed: 'failed',
  PaymentStatusEnum.refunded: 'refunded',
  PaymentStatusEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};

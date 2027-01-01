// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payout.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PayoutCWProxy {
  Payout id(String id);

  Payout laundryName(String laundryName);

  Payout cutoffAt(DateTime cutoffAt);

  Payout orders(int orders);

  Payout amount(int amount);

  Payout status(PayoutStatusEnum status);

  Payout reference(String? reference);

  Payout paidAt(DateTime? paidAt);

  Payout payoutPhone(String? payoutPhone);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Payout(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Payout(...).copyWith(id: 12, name: "My name")
  /// ```
  Payout call({
    String id,
    String laundryName,
    DateTime cutoffAt,
    int orders,
    int amount,
    PayoutStatusEnum status,
    String? reference,
    DateTime? paidAt,
    String? payoutPhone,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfPayout.copyWith(...)` or call `instanceOfPayout.copyWith.fieldName(value)` for a single field.
class _$PayoutCWProxyImpl implements _$PayoutCWProxy {
  const _$PayoutCWProxyImpl(this._value);

  final Payout _value;

  @override
  Payout id(String id) => call(id: id);

  @override
  Payout laundryName(String laundryName) => call(laundryName: laundryName);

  @override
  Payout cutoffAt(DateTime cutoffAt) => call(cutoffAt: cutoffAt);

  @override
  Payout orders(int orders) => call(orders: orders);

  @override
  Payout amount(int amount) => call(amount: amount);

  @override
  Payout status(PayoutStatusEnum status) => call(status: status);

  @override
  Payout reference(String? reference) => call(reference: reference);

  @override
  Payout paidAt(DateTime? paidAt) => call(paidAt: paidAt);

  @override
  Payout payoutPhone(String? payoutPhone) => call(payoutPhone: payoutPhone);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Payout(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Payout(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  Payout call({
    Object? id = const $CopyWithPlaceholder(),
    Object? laundryName = const $CopyWithPlaceholder(),
    Object? cutoffAt = const $CopyWithPlaceholder(),
    Object? orders = const $CopyWithPlaceholder(),
    Object? amount = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? reference = const $CopyWithPlaceholder(),
    Object? paidAt = const $CopyWithPlaceholder(),
    Object? payoutPhone = const $CopyWithPlaceholder(),
  }) {
    return Payout(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      laundryName:
          laundryName == const $CopyWithPlaceholder() || laundryName == null
          ? _value.laundryName
          // ignore: cast_nullable_to_non_nullable
          : laundryName as String,
      cutoffAt: cutoffAt == const $CopyWithPlaceholder() || cutoffAt == null
          ? _value.cutoffAt
          // ignore: cast_nullable_to_non_nullable
          : cutoffAt as DateTime,
      orders: orders == const $CopyWithPlaceholder() || orders == null
          ? _value.orders
          // ignore: cast_nullable_to_non_nullable
          : orders as int,
      amount: amount == const $CopyWithPlaceholder() || amount == null
          ? _value.amount
          // ignore: cast_nullable_to_non_nullable
          : amount as int,
      status: status == const $CopyWithPlaceholder() || status == null
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as PayoutStatusEnum,
      reference: reference == const $CopyWithPlaceholder()
          ? _value.reference
          // ignore: cast_nullable_to_non_nullable
          : reference as String?,
      paidAt: paidAt == const $CopyWithPlaceholder()
          ? _value.paidAt
          // ignore: cast_nullable_to_non_nullable
          : paidAt as DateTime?,
      payoutPhone: payoutPhone == const $CopyWithPlaceholder()
          ? _value.payoutPhone
          // ignore: cast_nullable_to_non_nullable
          : payoutPhone as String?,
    );
  }
}

extension $PayoutCopyWith on Payout {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfPayout.copyWith(...)` or `instanceOfPayout.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PayoutCWProxy get copyWith => _$PayoutCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Payout _$PayoutFromJson(Map<String, dynamic> json) => $checkedCreate(
  'Payout',
  json,
  ($checkedConvert) {
    $checkKeys(
      json,
      requiredKeys: const [
        'id',
        'laundryName',
        'cutoffAt',
        'orders',
        'amount',
        'status',
        'reference',
        'paidAt',
        'payoutPhone',
      ],
    );
    final val = Payout(
      id: $checkedConvert('id', (v) => v as String),
      laundryName: $checkedConvert('laundryName', (v) => v as String),
      cutoffAt: $checkedConvert('cutoffAt', (v) => DateTime.parse(v as String)),
      orders: $checkedConvert('orders', (v) => (v as num).toInt()),
      amount: $checkedConvert('amount', (v) => (v as num).toInt()),
      status: $checkedConvert(
        'status',
        (v) => $enumDecode(
          _$PayoutStatusEnumEnumMap,
          v,
          unknownValue: PayoutStatusEnum.unknownDefaultOpenApi,
        ),
      ),
      reference: $checkedConvert('reference', (v) => v as String?),
      paidAt: $checkedConvert(
        'paidAt',
        (v) => v == null ? null : DateTime.parse(v as String),
      ),
      payoutPhone: $checkedConvert('payoutPhone', (v) => v as String?),
    );
    return val;
  },
);

Map<String, dynamic> _$PayoutToJson(Payout instance) => <String, dynamic>{
  'id': instance.id,
  'laundryName': instance.laundryName,
  'cutoffAt': instance.cutoffAt.toIso8601String(),
  'orders': instance.orders,
  'amount': instance.amount,
  'status': _$PayoutStatusEnumEnumMap[instance.status]!,
  'reference': instance.reference,
  'paidAt': instance.paidAt?.toIso8601String(),
  'payoutPhone': instance.payoutPhone,
};

const _$PayoutStatusEnumEnumMap = {
  PayoutStatusEnum.prepared: 'prepared',
  PayoutStatusEnum.paid: 'paid',
  PayoutStatusEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};

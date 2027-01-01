// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cash_line.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CashLineCWProxy {
  CashLine orderCode(String orderCode);

  CashLine customer(String customer);

  CashLine amount(int amount);

  CashLine at(DateTime at);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CashLine(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CashLine(...).copyWith(id: 12, name: "My name")
  /// ```
  CashLine call({String orderCode, String customer, int amount, DateTime at});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfCashLine.copyWith(...)` or call `instanceOfCashLine.copyWith.fieldName(value)` for a single field.
class _$CashLineCWProxyImpl implements _$CashLineCWProxy {
  const _$CashLineCWProxyImpl(this._value);

  final CashLine _value;

  @override
  CashLine orderCode(String orderCode) => call(orderCode: orderCode);

  @override
  CashLine customer(String customer) => call(customer: customer);

  @override
  CashLine amount(int amount) => call(amount: amount);

  @override
  CashLine at(DateTime at) => call(at: at);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CashLine(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CashLine(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  CashLine call({
    Object? orderCode = const $CopyWithPlaceholder(),
    Object? customer = const $CopyWithPlaceholder(),
    Object? amount = const $CopyWithPlaceholder(),
    Object? at = const $CopyWithPlaceholder(),
  }) {
    return CashLine(
      orderCode: orderCode == const $CopyWithPlaceholder() || orderCode == null
          ? _value.orderCode
          // ignore: cast_nullable_to_non_nullable
          : orderCode as String,
      customer: customer == const $CopyWithPlaceholder() || customer == null
          ? _value.customer
          // ignore: cast_nullable_to_non_nullable
          : customer as String,
      amount: amount == const $CopyWithPlaceholder() || amount == null
          ? _value.amount
          // ignore: cast_nullable_to_non_nullable
          : amount as int,
      at: at == const $CopyWithPlaceholder() || at == null
          ? _value.at
          // ignore: cast_nullable_to_non_nullable
          : at as DateTime,
    );
  }
}

extension $CashLineCopyWith on CashLine {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfCashLine.copyWith(...)` or `instanceOfCashLine.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CashLineCWProxy get copyWith => _$CashLineCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CashLine _$CashLineFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CashLine', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['orderCode', 'customer', 'amount', 'at'],
      );
      final val = CashLine(
        orderCode: $checkedConvert('orderCode', (v) => v as String),
        customer: $checkedConvert('customer', (v) => v as String),
        amount: $checkedConvert('amount', (v) => (v as num).toInt()),
        at: $checkedConvert('at', (v) => DateTime.parse(v as String)),
      );
      return val;
    });

Map<String, dynamic> _$CashLineToJson(CashLine instance) => <String, dynamic>{
  'orderCode': instance.orderCode,
  'customer': instance.customer,
  'amount': instance.amount,
  'at': instance.at.toIso8601String(),
};

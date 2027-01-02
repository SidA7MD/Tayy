// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'deposit.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$DepositCWProxy {
  Deposit amount(int amount);

  Deposit reference(String reference);

  Deposit cashAtOffice(int cashAtOffice);

  Deposit at(DateTime at);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Deposit(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Deposit(...).copyWith(id: 12, name: "My name")
  /// ```
  Deposit call({int amount, String reference, int cashAtOffice, DateTime at});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfDeposit.copyWith(...)` or call `instanceOfDeposit.copyWith.fieldName(value)` for a single field.
class _$DepositCWProxyImpl implements _$DepositCWProxy {
  const _$DepositCWProxyImpl(this._value);

  final Deposit _value;

  @override
  Deposit amount(int amount) => call(amount: amount);

  @override
  Deposit reference(String reference) => call(reference: reference);

  @override
  Deposit cashAtOffice(int cashAtOffice) => call(cashAtOffice: cashAtOffice);

  @override
  Deposit at(DateTime at) => call(at: at);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Deposit(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Deposit(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  Deposit call({
    Object? amount = const $CopyWithPlaceholder(),
    Object? reference = const $CopyWithPlaceholder(),
    Object? cashAtOffice = const $CopyWithPlaceholder(),
    Object? at = const $CopyWithPlaceholder(),
  }) {
    return Deposit(
      amount: amount == const $CopyWithPlaceholder() || amount == null
          ? _value.amount
          // ignore: cast_nullable_to_non_nullable
          : amount as int,
      reference: reference == const $CopyWithPlaceholder() || reference == null
          ? _value.reference
          // ignore: cast_nullable_to_non_nullable
          : reference as String,
      cashAtOffice:
          cashAtOffice == const $CopyWithPlaceholder() || cashAtOffice == null
          ? _value.cashAtOffice
          // ignore: cast_nullable_to_non_nullable
          : cashAtOffice as int,
      at: at == const $CopyWithPlaceholder() || at == null
          ? _value.at
          // ignore: cast_nullable_to_non_nullable
          : at as DateTime,
    );
  }
}

extension $DepositCopyWith on Deposit {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfDeposit.copyWith(...)` or `instanceOfDeposit.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$DepositCWProxy get copyWith => _$DepositCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Deposit _$DepositFromJson(Map<String, dynamic> json) => $checkedCreate(
  'Deposit',
  json,
  ($checkedConvert) {
    $checkKeys(
      json,
      requiredKeys: const ['amount', 'reference', 'cashAtOffice', 'at'],
    );
    final val = Deposit(
      amount: $checkedConvert('amount', (v) => (v as num).toInt()),
      reference: $checkedConvert('reference', (v) => v as String),
      cashAtOffice: $checkedConvert('cashAtOffice', (v) => (v as num).toInt()),
      at: $checkedConvert('at', (v) => DateTime.parse(v as String)),
    );
    return val;
  },
);

Map<String, dynamic> _$DepositToJson(Deposit instance) => <String, dynamic>{
  'amount': instance.amount,
  'reference': instance.reference,
  'cashAtOffice': instance.cashAtOffice,
  'at': instance.at.toIso8601String(),
};

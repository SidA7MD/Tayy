// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'deposit_input.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$DepositInputCWProxy {
  DepositInput amount(int amount);

  DepositInput reference(String reference);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `DepositInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// DepositInput(...).copyWith(id: 12, name: "My name")
  /// ```
  DepositInput call({int amount, String reference});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfDepositInput.copyWith(...)` or call `instanceOfDepositInput.copyWith.fieldName(value)` for a single field.
class _$DepositInputCWProxyImpl implements _$DepositInputCWProxy {
  const _$DepositInputCWProxyImpl(this._value);

  final DepositInput _value;

  @override
  DepositInput amount(int amount) => call(amount: amount);

  @override
  DepositInput reference(String reference) => call(reference: reference);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `DepositInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// DepositInput(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  DepositInput call({
    Object? amount = const $CopyWithPlaceholder(),
    Object? reference = const $CopyWithPlaceholder(),
  }) {
    return DepositInput(
      amount: amount == const $CopyWithPlaceholder() || amount == null
          ? _value.amount
          // ignore: cast_nullable_to_non_nullable
          : amount as int,
      reference: reference == const $CopyWithPlaceholder() || reference == null
          ? _value.reference
          // ignore: cast_nullable_to_non_nullable
          : reference as String,
    );
  }
}

extension $DepositInputCopyWith on DepositInput {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfDepositInput.copyWith(...)` or `instanceOfDepositInput.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$DepositInputCWProxy get copyWith => _$DepositInputCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DepositInput _$DepositInputFromJson(Map<String, dynamic> json) =>
    $checkedCreate('DepositInput', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['amount', 'reference']);
      final val = DepositInput(
        amount: $checkedConvert('amount', (v) => (v as num).toInt()),
        reference: $checkedConvert('reference', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$DepositInputToJson(DepositInput instance) =>
    <String, dynamic>{
      'amount': instance.amount,
      'reference': instance.reference,
    };

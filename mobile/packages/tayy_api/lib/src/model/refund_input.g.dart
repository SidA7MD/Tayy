// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'refund_input.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RefundInputCWProxy {
  RefundInput amount(int amount);

  RefundInput reference(String reference);

  RefundInput reason(String reason);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `RefundInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// RefundInput(...).copyWith(id: 12, name: "My name")
  /// ```
  RefundInput call({int amount, String reference, String reason});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfRefundInput.copyWith(...)` or call `instanceOfRefundInput.copyWith.fieldName(value)` for a single field.
class _$RefundInputCWProxyImpl implements _$RefundInputCWProxy {
  const _$RefundInputCWProxyImpl(this._value);

  final RefundInput _value;

  @override
  RefundInput amount(int amount) => call(amount: amount);

  @override
  RefundInput reference(String reference) => call(reference: reference);

  @override
  RefundInput reason(String reason) => call(reason: reason);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `RefundInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// RefundInput(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  RefundInput call({
    Object? amount = const $CopyWithPlaceholder(),
    Object? reference = const $CopyWithPlaceholder(),
    Object? reason = const $CopyWithPlaceholder(),
  }) {
    return RefundInput(
      amount: amount == const $CopyWithPlaceholder() || amount == null
          ? _value.amount
          // ignore: cast_nullable_to_non_nullable
          : amount as int,
      reference: reference == const $CopyWithPlaceholder() || reference == null
          ? _value.reference
          // ignore: cast_nullable_to_non_nullable
          : reference as String,
      reason: reason == const $CopyWithPlaceholder() || reason == null
          ? _value.reason
          // ignore: cast_nullable_to_non_nullable
          : reason as String,
    );
  }
}

extension $RefundInputCopyWith on RefundInput {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfRefundInput.copyWith(...)` or `instanceOfRefundInput.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RefundInputCWProxy get copyWith => _$RefundInputCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RefundInput _$RefundInputFromJson(Map<String, dynamic> json) =>
    $checkedCreate('RefundInput', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['amount', 'reference', 'reason']);
      final val = RefundInput(
        amount: $checkedConvert('amount', (v) => (v as num).toInt()),
        reference: $checkedConvert('reference', (v) => v as String),
        reason: $checkedConvert('reason', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$RefundInputToJson(RefundInput instance) =>
    <String, dynamic>{
      'amount': instance.amount,
      'reference': instance.reference,
      'reason': instance.reason,
    };

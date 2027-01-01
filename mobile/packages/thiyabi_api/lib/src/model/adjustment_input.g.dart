// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'adjustment_input.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdjustmentInputCWProxy {
  AdjustmentInput amount(int amount);

  AdjustmentInput reason(String reason);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdjustmentInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdjustmentInput(...).copyWith(id: 12, name: "My name")
  /// ```
  AdjustmentInput call({int amount, String reason});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdjustmentInput.copyWith(...)` or call `instanceOfAdjustmentInput.copyWith.fieldName(value)` for a single field.
class _$AdjustmentInputCWProxyImpl implements _$AdjustmentInputCWProxy {
  const _$AdjustmentInputCWProxyImpl(this._value);

  final AdjustmentInput _value;

  @override
  AdjustmentInput amount(int amount) => call(amount: amount);

  @override
  AdjustmentInput reason(String reason) => call(reason: reason);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdjustmentInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdjustmentInput(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdjustmentInput call({
    Object? amount = const $CopyWithPlaceholder(),
    Object? reason = const $CopyWithPlaceholder(),
  }) {
    return AdjustmentInput(
      amount: amount == const $CopyWithPlaceholder() || amount == null
          ? _value.amount
          // ignore: cast_nullable_to_non_nullable
          : amount as int,
      reason: reason == const $CopyWithPlaceholder() || reason == null
          ? _value.reason
          // ignore: cast_nullable_to_non_nullable
          : reason as String,
    );
  }
}

extension $AdjustmentInputCopyWith on AdjustmentInput {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdjustmentInput.copyWith(...)` or `instanceOfAdjustmentInput.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdjustmentInputCWProxy get copyWith => _$AdjustmentInputCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdjustmentInput _$AdjustmentInputFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AdjustmentInput', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['amount', 'reason']);
      final val = AdjustmentInput(
        amount: $checkedConvert('amount', (v) => (v as num).toInt()),
        reason: $checkedConvert('reason', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$AdjustmentInputToJson(AdjustmentInput instance) =>
    <String, dynamic>{'amount': instance.amount, 'reason': instance.reason};

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payout_paid.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PayoutPaidCWProxy {
  PayoutPaid reference(String reference);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PayoutPaid(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PayoutPaid(...).copyWith(id: 12, name: "My name")
  /// ```
  PayoutPaid call({String reference});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfPayoutPaid.copyWith(...)` or call `instanceOfPayoutPaid.copyWith.fieldName(value)` for a single field.
class _$PayoutPaidCWProxyImpl implements _$PayoutPaidCWProxy {
  const _$PayoutPaidCWProxyImpl(this._value);

  final PayoutPaid _value;

  @override
  PayoutPaid reference(String reference) => call(reference: reference);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PayoutPaid(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PayoutPaid(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  PayoutPaid call({Object? reference = const $CopyWithPlaceholder()}) {
    return PayoutPaid(
      reference: reference == const $CopyWithPlaceholder() || reference == null
          ? _value.reference
          // ignore: cast_nullable_to_non_nullable
          : reference as String,
    );
  }
}

extension $PayoutPaidCopyWith on PayoutPaid {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfPayoutPaid.copyWith(...)` or `instanceOfPayoutPaid.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PayoutPaidCWProxy get copyWith => _$PayoutPaidCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PayoutPaid _$PayoutPaidFromJson(Map<String, dynamic> json) =>
    $checkedCreate('PayoutPaid', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['reference']);
      final val = PayoutPaid(
        reference: $checkedConvert('reference', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$PayoutPaidToJson(PayoutPaid instance) =>
    <String, dynamic>{'reference': instance.reference};

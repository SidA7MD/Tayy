// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payment_check.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PaymentCheckCWProxy {
  PaymentCheck found(bool found);

  PaymentCheck note(String? note);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PaymentCheck(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PaymentCheck(...).copyWith(id: 12, name: "My name")
  /// ```
  PaymentCheck call({bool found, String? note});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfPaymentCheck.copyWith(...)` or call `instanceOfPaymentCheck.copyWith.fieldName(value)` for a single field.
class _$PaymentCheckCWProxyImpl implements _$PaymentCheckCWProxy {
  const _$PaymentCheckCWProxyImpl(this._value);

  final PaymentCheck _value;

  @override
  PaymentCheck found(bool found) => call(found: found);

  @override
  PaymentCheck note(String? note) => call(note: note);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PaymentCheck(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PaymentCheck(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  PaymentCheck call({
    Object? found = const $CopyWithPlaceholder(),
    Object? note = const $CopyWithPlaceholder(),
  }) {
    return PaymentCheck(
      found: found == const $CopyWithPlaceholder() || found == null
          ? _value.found
          // ignore: cast_nullable_to_non_nullable
          : found as bool,
      note: note == const $CopyWithPlaceholder()
          ? _value.note
          // ignore: cast_nullable_to_non_nullable
          : note as String?,
    );
  }
}

extension $PaymentCheckCopyWith on PaymentCheck {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfPaymentCheck.copyWith(...)` or `instanceOfPaymentCheck.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PaymentCheckCWProxy get copyWith => _$PaymentCheckCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PaymentCheck _$PaymentCheckFromJson(Map<String, dynamic> json) =>
    $checkedCreate('PaymentCheck', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['found']);
      final val = PaymentCheck(
        found: $checkedConvert('found', (v) => v as bool),
        note: $checkedConvert('note', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$PaymentCheckToJson(PaymentCheck instance) =>
    <String, dynamic>{'found': instance.found, 'note': ?instance.note};

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bankily_pay_input.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$BankilyPayInputCWProxy {
  BankilyPayInput payerPhone(String payerPhone);

  BankilyPayInput passcode(String passcode);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `BankilyPayInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// BankilyPayInput(...).copyWith(id: 12, name: "My name")
  /// ```
  BankilyPayInput call({String payerPhone, String passcode});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfBankilyPayInput.copyWith(...)` or call `instanceOfBankilyPayInput.copyWith.fieldName(value)` for a single field.
class _$BankilyPayInputCWProxyImpl implements _$BankilyPayInputCWProxy {
  const _$BankilyPayInputCWProxyImpl(this._value);

  final BankilyPayInput _value;

  @override
  BankilyPayInput payerPhone(String payerPhone) => call(payerPhone: payerPhone);

  @override
  BankilyPayInput passcode(String passcode) => call(passcode: passcode);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `BankilyPayInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// BankilyPayInput(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  BankilyPayInput call({
    Object? payerPhone = const $CopyWithPlaceholder(),
    Object? passcode = const $CopyWithPlaceholder(),
  }) {
    return BankilyPayInput(
      payerPhone:
          payerPhone == const $CopyWithPlaceholder() || payerPhone == null
          ? _value.payerPhone
          // ignore: cast_nullable_to_non_nullable
          : payerPhone as String,
      passcode: passcode == const $CopyWithPlaceholder() || passcode == null
          ? _value.passcode
          // ignore: cast_nullable_to_non_nullable
          : passcode as String,
    );
  }
}

extension $BankilyPayInputCopyWith on BankilyPayInput {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfBankilyPayInput.copyWith(...)` or `instanceOfBankilyPayInput.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$BankilyPayInputCWProxy get copyWith => _$BankilyPayInputCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BankilyPayInput _$BankilyPayInputFromJson(Map<String, dynamic> json) =>
    $checkedCreate('BankilyPayInput', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['payerPhone', 'passcode']);
      final val = BankilyPayInput(
        payerPhone: $checkedConvert('payerPhone', (v) => v as String),
        passcode: $checkedConvert('passcode', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$BankilyPayInputToJson(BankilyPayInput instance) =>
    <String, dynamic>{
      'payerPhone': instance.payerPhone,
      'passcode': instance.passcode,
    };

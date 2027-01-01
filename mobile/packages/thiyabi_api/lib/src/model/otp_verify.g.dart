// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'otp_verify.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$OtpVerifyCWProxy {
  OtpVerify challengeId(String challengeId);

  OtpVerify code(String code);

  OtpVerify device(Device device);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `OtpVerify(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// OtpVerify(...).copyWith(id: 12, name: "My name")
  /// ```
  OtpVerify call({String challengeId, String code, Device device});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfOtpVerify.copyWith(...)` or call `instanceOfOtpVerify.copyWith.fieldName(value)` for a single field.
class _$OtpVerifyCWProxyImpl implements _$OtpVerifyCWProxy {
  const _$OtpVerifyCWProxyImpl(this._value);

  final OtpVerify _value;

  @override
  OtpVerify challengeId(String challengeId) => call(challengeId: challengeId);

  @override
  OtpVerify code(String code) => call(code: code);

  @override
  OtpVerify device(Device device) => call(device: device);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `OtpVerify(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// OtpVerify(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  OtpVerify call({
    Object? challengeId = const $CopyWithPlaceholder(),
    Object? code = const $CopyWithPlaceholder(),
    Object? device = const $CopyWithPlaceholder(),
  }) {
    return OtpVerify(
      challengeId:
          challengeId == const $CopyWithPlaceholder() || challengeId == null
          ? _value.challengeId
          // ignore: cast_nullable_to_non_nullable
          : challengeId as String,
      code: code == const $CopyWithPlaceholder() || code == null
          ? _value.code
          // ignore: cast_nullable_to_non_nullable
          : code as String,
      device: device == const $CopyWithPlaceholder() || device == null
          ? _value.device
          // ignore: cast_nullable_to_non_nullable
          : device as Device,
    );
  }
}

extension $OtpVerifyCopyWith on OtpVerify {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfOtpVerify.copyWith(...)` or `instanceOfOtpVerify.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$OtpVerifyCWProxy get copyWith => _$OtpVerifyCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OtpVerify _$OtpVerifyFromJson(Map<String, dynamic> json) =>
    $checkedCreate('OtpVerify', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['challengeId', 'code', 'device']);
      final val = OtpVerify(
        challengeId: $checkedConvert('challengeId', (v) => v as String),
        code: $checkedConvert('code', (v) => v as String),
        device: $checkedConvert(
          'device',
          (v) => Device.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$OtpVerifyToJson(OtpVerify instance) => <String, dynamic>{
  'challengeId': instance.challengeId,
  'code': instance.code,
  'device': instance.device.toJson(),
};

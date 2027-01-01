// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mfa_verify.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MfaVerifyCWProxy {
  MfaVerify mfaToken(String mfaToken);

  MfaVerify code(String code);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MfaVerify(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MfaVerify(...).copyWith(id: 12, name: "My name")
  /// ```
  MfaVerify call({String mfaToken, String code});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfMfaVerify.copyWith(...)` or call `instanceOfMfaVerify.copyWith.fieldName(value)` for a single field.
class _$MfaVerifyCWProxyImpl implements _$MfaVerifyCWProxy {
  const _$MfaVerifyCWProxyImpl(this._value);

  final MfaVerify _value;

  @override
  MfaVerify mfaToken(String mfaToken) => call(mfaToken: mfaToken);

  @override
  MfaVerify code(String code) => call(code: code);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MfaVerify(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MfaVerify(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  MfaVerify call({
    Object? mfaToken = const $CopyWithPlaceholder(),
    Object? code = const $CopyWithPlaceholder(),
  }) {
    return MfaVerify(
      mfaToken: mfaToken == const $CopyWithPlaceholder() || mfaToken == null
          ? _value.mfaToken
          // ignore: cast_nullable_to_non_nullable
          : mfaToken as String,
      code: code == const $CopyWithPlaceholder() || code == null
          ? _value.code
          // ignore: cast_nullable_to_non_nullable
          : code as String,
    );
  }
}

extension $MfaVerifyCopyWith on MfaVerify {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfMfaVerify.copyWith(...)` or `instanceOfMfaVerify.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MfaVerifyCWProxy get copyWith => _$MfaVerifyCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MfaVerify _$MfaVerifyFromJson(Map<String, dynamic> json) =>
    $checkedCreate('MfaVerify', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['mfaToken', 'code']);
      final val = MfaVerify(
        mfaToken: $checkedConvert('mfaToken', (v) => v as String),
        code: $checkedConvert('code', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$MfaVerifyToJson(MfaVerify instance) => <String, dynamic>{
  'mfaToken': instance.mfaToken,
  'code': instance.code,
};

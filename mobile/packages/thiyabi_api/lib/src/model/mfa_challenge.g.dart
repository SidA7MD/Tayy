// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mfa_challenge.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MfaChallengeCWProxy {
  MfaChallenge mfaToken(String mfaToken);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MfaChallenge(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MfaChallenge(...).copyWith(id: 12, name: "My name")
  /// ```
  MfaChallenge call({String mfaToken});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfMfaChallenge.copyWith(...)` or call `instanceOfMfaChallenge.copyWith.fieldName(value)` for a single field.
class _$MfaChallengeCWProxyImpl implements _$MfaChallengeCWProxy {
  const _$MfaChallengeCWProxyImpl(this._value);

  final MfaChallenge _value;

  @override
  MfaChallenge mfaToken(String mfaToken) => call(mfaToken: mfaToken);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MfaChallenge(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MfaChallenge(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  MfaChallenge call({Object? mfaToken = const $CopyWithPlaceholder()}) {
    return MfaChallenge(
      mfaToken: mfaToken == const $CopyWithPlaceholder() || mfaToken == null
          ? _value.mfaToken
          // ignore: cast_nullable_to_non_nullable
          : mfaToken as String,
    );
  }
}

extension $MfaChallengeCopyWith on MfaChallenge {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfMfaChallenge.copyWith(...)` or `instanceOfMfaChallenge.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MfaChallengeCWProxy get copyWith => _$MfaChallengeCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MfaChallenge _$MfaChallengeFromJson(Map<String, dynamic> json) =>
    $checkedCreate('MfaChallenge', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['mfaToken']);
      final val = MfaChallenge(
        mfaToken: $checkedConvert('mfaToken', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$MfaChallengeToJson(MfaChallenge instance) =>
    <String, dynamic>{'mfaToken': instance.mfaToken};

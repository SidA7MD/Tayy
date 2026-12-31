// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'otp_result.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$OtpResultCWProxy {
  OtpResult outcome(OtpResultOutcomeEnum outcome);

  OtpResult tokens(Tokens? tokens);

  OtpResult signupToken(String? signupToken);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `OtpResult(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// OtpResult(...).copyWith(id: 12, name: "My name")
  /// ```
  OtpResult call({
    OtpResultOutcomeEnum outcome,
    Tokens? tokens,
    String? signupToken,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfOtpResult.copyWith(...)` or call `instanceOfOtpResult.copyWith.fieldName(value)` for a single field.
class _$OtpResultCWProxyImpl implements _$OtpResultCWProxy {
  const _$OtpResultCWProxyImpl(this._value);

  final OtpResult _value;

  @override
  OtpResult outcome(OtpResultOutcomeEnum outcome) => call(outcome: outcome);

  @override
  OtpResult tokens(Tokens? tokens) => call(tokens: tokens);

  @override
  OtpResult signupToken(String? signupToken) => call(signupToken: signupToken);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `OtpResult(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// OtpResult(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  OtpResult call({
    Object? outcome = const $CopyWithPlaceholder(),
    Object? tokens = const $CopyWithPlaceholder(),
    Object? signupToken = const $CopyWithPlaceholder(),
  }) {
    return OtpResult(
      outcome: outcome == const $CopyWithPlaceholder() || outcome == null
          ? _value.outcome
          // ignore: cast_nullable_to_non_nullable
          : outcome as OtpResultOutcomeEnum,
      tokens: tokens == const $CopyWithPlaceholder()
          ? _value.tokens
          // ignore: cast_nullable_to_non_nullable
          : tokens as Tokens?,
      signupToken: signupToken == const $CopyWithPlaceholder()
          ? _value.signupToken
          // ignore: cast_nullable_to_non_nullable
          : signupToken as String?,
    );
  }
}

extension $OtpResultCopyWith on OtpResult {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfOtpResult.copyWith(...)` or `instanceOfOtpResult.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$OtpResultCWProxy get copyWith => _$OtpResultCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OtpResult _$OtpResultFromJson(Map<String, dynamic> json) => $checkedCreate(
  'OtpResult',
  json,
  ($checkedConvert) {
    $checkKeys(json, requiredKeys: const ['outcome', 'tokens', 'signupToken']);
    final val = OtpResult(
      outcome: $checkedConvert(
        'outcome',
        (v) => $enumDecode(
          _$OtpResultOutcomeEnumEnumMap,
          v,
          unknownValue: OtpResultOutcomeEnum.unknownDefaultOpenApi,
        ),
      ),
      tokens: $checkedConvert(
        'tokens',
        (v) => v == null ? null : Tokens.fromJson(v as Map<String, dynamic>),
      ),
      signupToken: $checkedConvert('signupToken', (v) => v as String?),
    );
    return val;
  },
);

Map<String, dynamic> _$OtpResultToJson(OtpResult instance) => <String, dynamic>{
  'outcome': _$OtpResultOutcomeEnumEnumMap[instance.outcome]!,
  'tokens': instance.tokens?.toJson(),
  'signupToken': instance.signupToken,
};

const _$OtpResultOutcomeEnumEnumMap = {
  OtpResultOutcomeEnum.signedIn: 'signed_in',
  OtpResultOutcomeEnum.signupRequired: 'signup_required',
  OtpResultOutcomeEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};

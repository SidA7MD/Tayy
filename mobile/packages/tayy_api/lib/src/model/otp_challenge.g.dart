// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'otp_challenge.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$OtpChallengeCWProxy {
  OtpChallenge challengeId(String challengeId);

  OtpChallenge codeLength(int codeLength);

  OtpChallenge channel(OtpChallengeChannelEnum channel);

  OtpChallenge resendAfterSeconds(int resendAfterSeconds);

  OtpChallenge expiresInSeconds(int expiresInSeconds);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `OtpChallenge(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// OtpChallenge(...).copyWith(id: 12, name: "My name")
  /// ```
  OtpChallenge call({
    String challengeId,
    int codeLength,
    OtpChallengeChannelEnum channel,
    int resendAfterSeconds,
    int expiresInSeconds,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfOtpChallenge.copyWith(...)` or call `instanceOfOtpChallenge.copyWith.fieldName(value)` for a single field.
class _$OtpChallengeCWProxyImpl implements _$OtpChallengeCWProxy {
  const _$OtpChallengeCWProxyImpl(this._value);

  final OtpChallenge _value;

  @override
  OtpChallenge challengeId(String challengeId) =>
      call(challengeId: challengeId);

  @override
  OtpChallenge codeLength(int codeLength) => call(codeLength: codeLength);

  @override
  OtpChallenge channel(OtpChallengeChannelEnum channel) =>
      call(channel: channel);

  @override
  OtpChallenge resendAfterSeconds(int resendAfterSeconds) =>
      call(resendAfterSeconds: resendAfterSeconds);

  @override
  OtpChallenge expiresInSeconds(int expiresInSeconds) =>
      call(expiresInSeconds: expiresInSeconds);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `OtpChallenge(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// OtpChallenge(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  OtpChallenge call({
    Object? challengeId = const $CopyWithPlaceholder(),
    Object? codeLength = const $CopyWithPlaceholder(),
    Object? channel = const $CopyWithPlaceholder(),
    Object? resendAfterSeconds = const $CopyWithPlaceholder(),
    Object? expiresInSeconds = const $CopyWithPlaceholder(),
  }) {
    return OtpChallenge(
      challengeId:
          challengeId == const $CopyWithPlaceholder() || challengeId == null
          ? _value.challengeId
          // ignore: cast_nullable_to_non_nullable
          : challengeId as String,
      codeLength:
          codeLength == const $CopyWithPlaceholder() || codeLength == null
          ? _value.codeLength
          // ignore: cast_nullable_to_non_nullable
          : codeLength as int,
      channel: channel == const $CopyWithPlaceholder() || channel == null
          ? _value.channel
          // ignore: cast_nullable_to_non_nullable
          : channel as OtpChallengeChannelEnum,
      resendAfterSeconds:
          resendAfterSeconds == const $CopyWithPlaceholder() ||
              resendAfterSeconds == null
          ? _value.resendAfterSeconds
          // ignore: cast_nullable_to_non_nullable
          : resendAfterSeconds as int,
      expiresInSeconds:
          expiresInSeconds == const $CopyWithPlaceholder() ||
              expiresInSeconds == null
          ? _value.expiresInSeconds
          // ignore: cast_nullable_to_non_nullable
          : expiresInSeconds as int,
    );
  }
}

extension $OtpChallengeCopyWith on OtpChallenge {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfOtpChallenge.copyWith(...)` or `instanceOfOtpChallenge.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$OtpChallengeCWProxy get copyWith => _$OtpChallengeCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OtpChallenge _$OtpChallengeFromJson(Map<String, dynamic> json) =>
    $checkedCreate('OtpChallenge', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'challengeId',
          'codeLength',
          'channel',
          'resendAfterSeconds',
          'expiresInSeconds',
        ],
      );
      final val = OtpChallenge(
        challengeId: $checkedConvert('challengeId', (v) => v as String),
        codeLength: $checkedConvert('codeLength', (v) => (v as num).toInt()),
        channel: $checkedConvert(
          'channel',
          (v) => $enumDecode(
            _$OtpChallengeChannelEnumEnumMap,
            v,
            unknownValue: OtpChallengeChannelEnum.unknownDefaultOpenApi,
          ),
        ),
        resendAfterSeconds: $checkedConvert(
          'resendAfterSeconds',
          (v) => (v as num).toInt(),
        ),
        expiresInSeconds: $checkedConvert(
          'expiresInSeconds',
          (v) => (v as num).toInt(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$OtpChallengeToJson(OtpChallenge instance) =>
    <String, dynamic>{
      'challengeId': instance.challengeId,
      'codeLength': instance.codeLength,
      'channel': _$OtpChallengeChannelEnumEnumMap[instance.channel]!,
      'resendAfterSeconds': instance.resendAfterSeconds,
      'expiresInSeconds': instance.expiresInSeconds,
    };

const _$OtpChallengeChannelEnumEnumMap = {
  OtpChallengeChannelEnum.whatsapp: 'whatsapp',
  OtpChallengeChannelEnum.sms: 'sms',
  OtpChallengeChannelEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};

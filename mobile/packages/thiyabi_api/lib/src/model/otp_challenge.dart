//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'otp_challenge.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class OtpChallenge {
  /// Returns a new [OtpChallenge] instance.
  OtpChallenge({
    required this.challengeId,

    required this.codeLength,

    required this.channel,

    required this.resendAfterSeconds,

    required this.expiresInSeconds,
  });

  @JsonKey(name: r'challengeId', required: true, includeIfNull: false)
  final String challengeId;

  @JsonKey(name: r'codeLength', required: true, includeIfNull: false)
  final int codeLength;

  @JsonKey(
    name: r'channel',
    required: true,
    includeIfNull: false,
    unknownEnumValue: OtpChallengeChannelEnum.unknownDefaultOpenApi,
  )
  final OtpChallengeChannelEnum channel;

  @JsonKey(name: r'resendAfterSeconds', required: true, includeIfNull: false)
  final int resendAfterSeconds;

  @JsonKey(name: r'expiresInSeconds', required: true, includeIfNull: false)
  final int expiresInSeconds;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OtpChallenge &&
          other.challengeId == challengeId &&
          other.codeLength == codeLength &&
          other.channel == channel &&
          other.resendAfterSeconds == resendAfterSeconds &&
          other.expiresInSeconds == expiresInSeconds;

  @override
  int get hashCode =>
      challengeId.hashCode +
      codeLength.hashCode +
      channel.hashCode +
      resendAfterSeconds.hashCode +
      expiresInSeconds.hashCode;

  factory OtpChallenge.fromJson(Map<String, dynamic> json) =>
      _$OtpChallengeFromJson(json);

  Map<String, dynamic> toJson() => _$OtpChallengeToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum OtpChallengeChannelEnum {
  @JsonValue(r'whatsapp')
  whatsapp(r'whatsapp'),
  @JsonValue(r'sms')
  sms(r'sms'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const OtpChallengeChannelEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

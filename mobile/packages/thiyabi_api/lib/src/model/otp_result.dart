//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:thiyabi_api/src/model/tokens.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'otp_result.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class OtpResult {
  /// Returns a new [OtpResult] instance.
  OtpResult({
    required this.outcome,

    required this.tokens,

    required this.signupToken,
  });

  @JsonKey(
    name: r'outcome',
    required: true,
    includeIfNull: false,
    unknownEnumValue: OtpResultOutcomeEnum.unknownDefaultOpenApi,
  )
  final OtpResultOutcomeEnum outcome;

  @JsonKey(name: r'tokens', required: true, includeIfNull: true)
  final Tokens? tokens;

  @JsonKey(name: r'signupToken', required: true, includeIfNull: true)
  final String? signupToken;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OtpResult &&
          other.outcome == outcome &&
          other.tokens == tokens &&
          other.signupToken == signupToken;

  @override
  int get hashCode =>
      outcome.hashCode +
      (tokens == null ? 0 : tokens.hashCode) +
      (signupToken == null ? 0 : signupToken.hashCode);

  factory OtpResult.fromJson(Map<String, dynamic> json) =>
      _$OtpResultFromJson(json);

  Map<String, dynamic> toJson() => _$OtpResultToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum OtpResultOutcomeEnum {
  @JsonValue(r'signed_in')
  signedIn(r'signed_in'),
  @JsonValue(r'signup_required')
  signupRequired(r'signup_required'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const OtpResultOutcomeEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

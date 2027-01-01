//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:thiyabi_api/src/model/device.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'signup.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Signup {
  /// Returns a new [Signup] instance.
  Signup({
    required this.signupToken,

    required this.fullName,

    required this.zoneId,

    required this.acceptedTermsVersion,

    required this.locale,

    required this.device,
  });

  @JsonKey(name: r'signupToken', required: true, includeIfNull: false)
  final String signupToken;

  @JsonKey(name: r'fullName', required: true, includeIfNull: false)
  final String fullName;

  @JsonKey(name: r'zoneId', required: true, includeIfNull: false)
  final String zoneId;

  @JsonKey(name: r'acceptedTermsVersion', required: true, includeIfNull: false)
  final String acceptedTermsVersion;

  @JsonKey(
    name: r'locale',
    required: true,
    includeIfNull: false,
    unknownEnumValue: SignupLocaleEnum.unknownDefaultOpenApi,
  )
  final SignupLocaleEnum locale;

  @JsonKey(name: r'device', required: true, includeIfNull: false)
  final Device device;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Signup &&
          other.signupToken == signupToken &&
          other.fullName == fullName &&
          other.zoneId == zoneId &&
          other.acceptedTermsVersion == acceptedTermsVersion &&
          other.locale == locale &&
          other.device == device;

  @override
  int get hashCode =>
      signupToken.hashCode +
      fullName.hashCode +
      zoneId.hashCode +
      acceptedTermsVersion.hashCode +
      locale.hashCode +
      device.hashCode;

  factory Signup.fromJson(Map<String, dynamic> json) => _$SignupFromJson(json);

  Map<String, dynamic> toJson() => _$SignupToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum SignupLocaleEnum {
  @JsonValue(r'ar')
  ar(r'ar'),
  @JsonValue(r'fr')
  fr(r'fr'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const SignupLocaleEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

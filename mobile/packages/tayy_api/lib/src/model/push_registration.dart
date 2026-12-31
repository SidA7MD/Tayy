//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'push_registration.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PushRegistration {
  /// Returns a new [PushRegistration] instance.
  PushRegistration({
    required this.pushToken,

    required this.platform,

    required this.appVersion,

    required this.locale,
  });

  @JsonKey(name: r'pushToken', required: true, includeIfNull: false)
  final String pushToken;

  @JsonKey(
    name: r'platform',
    required: true,
    includeIfNull: false,
    unknownEnumValue: PushRegistrationPlatformEnum.unknownDefaultOpenApi,
  )
  final PushRegistrationPlatformEnum platform;

  @JsonKey(name: r'appVersion', required: true, includeIfNull: false)
  final String appVersion;

  @JsonKey(
    name: r'locale',
    required: true,
    includeIfNull: false,
    unknownEnumValue: PushRegistrationLocaleEnum.unknownDefaultOpenApi,
  )
  final PushRegistrationLocaleEnum locale;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PushRegistration &&
          other.pushToken == pushToken &&
          other.platform == platform &&
          other.appVersion == appVersion &&
          other.locale == locale;

  @override
  int get hashCode =>
      pushToken.hashCode +
      platform.hashCode +
      appVersion.hashCode +
      locale.hashCode;

  factory PushRegistration.fromJson(Map<String, dynamic> json) =>
      _$PushRegistrationFromJson(json);

  Map<String, dynamic> toJson() => _$PushRegistrationToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum PushRegistrationPlatformEnum {
  @JsonValue(r'android')
  android(r'android'),
  @JsonValue(r'ios')
  ios(r'ios'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const PushRegistrationPlatformEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum PushRegistrationLocaleEnum {
  @JsonValue(r'ar')
  ar(r'ar'),
  @JsonValue(r'fr')
  fr(r'fr'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const PushRegistrationLocaleEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

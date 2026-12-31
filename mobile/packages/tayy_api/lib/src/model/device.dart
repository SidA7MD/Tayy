//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'device.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Device {
  /// Returns a new [Device] instance.
  Device({
    required this.name,

    required this.platform,

    required this.appVersion,
  });

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  @JsonKey(
    name: r'platform',
    required: true,
    includeIfNull: false,
    unknownEnumValue: DevicePlatformEnum.unknownDefaultOpenApi,
  )
  final DevicePlatformEnum platform;

  @JsonKey(name: r'appVersion', required: true, includeIfNull: false)
  final String appVersion;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Device &&
          other.name == name &&
          other.platform == platform &&
          other.appVersion == appVersion;

  @override
  int get hashCode => name.hashCode + platform.hashCode + appVersion.hashCode;

  factory Device.fromJson(Map<String, dynamic> json) => _$DeviceFromJson(json);

  Map<String, dynamic> toJson() => _$DeviceToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum DevicePlatformEnum {
  @JsonValue(r'android')
  android(r'android'),
  @JsonValue(r'ios')
  ios(r'ios'),
  @JsonValue(r'web')
  web(r'web'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const DevicePlatformEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

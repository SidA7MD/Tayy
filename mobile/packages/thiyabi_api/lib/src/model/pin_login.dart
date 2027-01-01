//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:thiyabi_api/src/model/device.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'pin_login.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PinLogin {
  /// Returns a new [PinLogin] instance.
  PinLogin({
    required this.app,

    required this.phone,

    required this.pin,

    required this.device,
  });

  @JsonKey(
    name: r'app',
    required: true,
    includeIfNull: false,
    unknownEnumValue: PinLoginAppEnum.unknownDefaultOpenApi,
  )
  final PinLoginAppEnum app;

  @JsonKey(name: r'phone', required: true, includeIfNull: false)
  final String phone;

  @JsonKey(name: r'pin', required: true, includeIfNull: false)
  final String pin;

  @JsonKey(name: r'device', required: true, includeIfNull: false)
  final Device device;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PinLogin &&
          other.app == app &&
          other.phone == phone &&
          other.pin == pin &&
          other.device == device;

  @override
  int get hashCode =>
      app.hashCode + phone.hashCode + pin.hashCode + device.hashCode;

  factory PinLogin.fromJson(Map<String, dynamic> json) =>
      _$PinLoginFromJson(json);

  Map<String, dynamic> toJson() => _$PinLoginToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum PinLoginAppEnum {
  @JsonValue(r'driver')
  driver(r'driver'),
  @JsonValue(r'laundry')
  laundry(r'laundry'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const PinLoginAppEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

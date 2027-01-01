//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:thiyabi_api/src/model/device.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'otp_verify.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class OtpVerify {
  /// Returns a new [OtpVerify] instance.
  OtpVerify({
    required this.challengeId,

    required this.code,

    required this.device,
  });

  @JsonKey(name: r'challengeId', required: true, includeIfNull: false)
  final String challengeId;

  @JsonKey(name: r'code', required: true, includeIfNull: false)
  final String code;

  @JsonKey(name: r'device', required: true, includeIfNull: false)
  final Device device;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OtpVerify &&
          other.challengeId == challengeId &&
          other.code == code &&
          other.device == device;

  @override
  int get hashCode => challengeId.hashCode + code.hashCode + device.hashCode;

  factory OtpVerify.fromJson(Map<String, dynamic> json) =>
      _$OtpVerifyFromJson(json);

  Map<String, dynamic> toJson() => _$OtpVerifyToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

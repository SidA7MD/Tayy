//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'otp_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class OtpRequest {
  /// Returns a new [OtpRequest] instance.
  OtpRequest({
    required this.phone,

    required this.purpose,

    this.channel,

    this.smsHash,
  });

  @JsonKey(name: r'phone', required: true, includeIfNull: false)
  final String phone;

  @JsonKey(
    name: r'purpose',
    required: true,
    includeIfNull: false,
    unknownEnumValue: OtpRequestPurposeEnum.unknownDefaultOpenApi,
  )
  final OtpRequestPurposeEnum purpose;

  /// Defaults to the cheapest channel that works for this number.
  @JsonKey(
    name: r'channel',
    required: false,
    includeIfNull: false,
    unknownEnumValue: OtpRequestChannelEnum.unknownDefaultOpenApi,
  )
  final OtpRequestChannelEnum? channel;

  /// Android SMS Retriever hash, so the code fills itself in.
  @JsonKey(name: r'smsHash', required: false, includeIfNull: false)
  final String? smsHash;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OtpRequest &&
          other.phone == phone &&
          other.purpose == purpose &&
          other.channel == channel &&
          other.smsHash == smsHash;

  @override
  int get hashCode =>
      phone.hashCode + purpose.hashCode + channel.hashCode + smsHash.hashCode;

  factory OtpRequest.fromJson(Map<String, dynamic> json) =>
      _$OtpRequestFromJson(json);

  Map<String, dynamic> toJson() => _$OtpRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum OtpRequestPurposeEnum {
  @JsonValue(r'login')
  login(r'login'),
  @JsonValue(r'signup')
  signup(r'signup'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const OtpRequestPurposeEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

/// Defaults to the cheapest channel that works for this number.
enum OtpRequestChannelEnum {
  @JsonValue(r'whatsapp')
  whatsapp(r'whatsapp'),
  @JsonValue(r'sms')
  sms(r'sms'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const OtpRequestChannelEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

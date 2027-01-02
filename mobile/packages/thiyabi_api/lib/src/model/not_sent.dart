//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'not_sent.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class NotSent {
  /// Returns a new [NotSent] instance.
  NotSent({required this.orderCode, required this.reason});

  @JsonKey(name: r'orderCode', required: true, includeIfNull: false)
  final String orderCode;

  @JsonKey(
    name: r'reason',
    required: true,
    includeIfNull: false,
    unknownEnumValue: NotSentReasonEnum.unknownDefaultOpenApi,
  )
  final NotSentReasonEnum reason;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NotSent &&
          other.orderCode == orderCode &&
          other.reason == reason;

  @override
  int get hashCode => orderCode.hashCode + reason.hashCode;

  factory NotSent.fromJson(Map<String, dynamic> json) =>
      _$NotSentFromJson(json);

  Map<String, dynamic> toJson() => _$NotSentToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum NotSentReasonEnum {
  @JsonValue(r'laundry_paused')
  laundryPaused(r'laundry_paused'),
  @JsonValue(r'laundry_over_capacity')
  laundryOverCapacity(r'laundry_over_capacity'),
  @JsonValue(r'no_driver')
  noDriver(r'no_driver'),
  @JsonValue(r'on_hold')
  onHold(r'on_hold'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const NotSentReasonEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

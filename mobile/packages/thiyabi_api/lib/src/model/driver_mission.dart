//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'driver_mission.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class DriverMission {
  /// Returns a new [DriverMission] instance.
  DriverMission({
    required this.orderCode,

    required this.type,

    required this.at,

    required this.cash,
  });

  @JsonKey(name: r'orderCode', required: true, includeIfNull: false)
  final String orderCode;

  @JsonKey(
    name: r'type',
    required: true,
    includeIfNull: false,
    unknownEnumValue: DriverMissionTypeEnum.unknownDefaultOpenApi,
  )
  final DriverMissionTypeEnum type;

  @JsonKey(name: r'at', required: true, includeIfNull: false)
  final DateTime at;

  /// Cash taken for it.
  // minimum: 0
  @JsonKey(name: r'cash', required: true, includeIfNull: false)
  final int cash;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DriverMission &&
          other.orderCode == orderCode &&
          other.type == type &&
          other.at == at &&
          other.cash == cash;

  @override
  int get hashCode =>
      orderCode.hashCode + type.hashCode + at.hashCode + cash.hashCode;

  factory DriverMission.fromJson(Map<String, dynamic> json) =>
      _$DriverMissionFromJson(json);

  Map<String, dynamic> toJson() => _$DriverMissionToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum DriverMissionTypeEnum {
  @JsonValue(r'pickup')
  pickup(r'pickup'),
  @JsonValue(r'delivery')
  delivery(r'delivery'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const DriverMissionTypeEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

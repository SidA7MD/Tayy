//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:thiyabi_api/src/model/zone.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_driver.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminDriver {
  /// Returns a new [AdminDriver] instance.
  AdminDriver({
    required this.id,

    required this.fullName,

    required this.phone,

    required this.vehicle,

    required this.plate,

    required this.zones,

    required this.onDuty,

    required this.cashOnHand,

    required this.cashLimit,

    required this.status,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'fullName', required: true, includeIfNull: false)
  final String fullName;

  @JsonKey(name: r'phone', required: true, includeIfNull: false)
  final String phone;

  @JsonKey(name: r'vehicle', required: true, includeIfNull: false)
  final String vehicle;

  @JsonKey(name: r'plate', required: true, includeIfNull: true)
  final String? plate;

  @JsonKey(name: r'zones', required: true, includeIfNull: false)
  final List<Zone> zones;

  @JsonKey(name: r'onDuty', required: true, includeIfNull: false)
  final bool onDuty;

  // minimum: 0
  @JsonKey(name: r'cashOnHand', required: true, includeIfNull: false)
  final int cashOnHand;

  // minimum: 0
  @JsonKey(name: r'cashLimit', required: true, includeIfNull: false)
  final int cashLimit;

  @JsonKey(
    name: r'status',
    required: true,
    includeIfNull: false,
    unknownEnumValue: AdminDriverStatusEnum.unknownDefaultOpenApi,
  )
  final AdminDriverStatusEnum status;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminDriver &&
          other.id == id &&
          other.fullName == fullName &&
          other.phone == phone &&
          other.vehicle == vehicle &&
          other.plate == plate &&
          other.zones == zones &&
          other.onDuty == onDuty &&
          other.cashOnHand == cashOnHand &&
          other.cashLimit == cashLimit &&
          other.status == status;

  @override
  int get hashCode =>
      id.hashCode +
      fullName.hashCode +
      phone.hashCode +
      vehicle.hashCode +
      (plate == null ? 0 : plate.hashCode) +
      zones.hashCode +
      onDuty.hashCode +
      cashOnHand.hashCode +
      cashLimit.hashCode +
      status.hashCode;

  factory AdminDriver.fromJson(Map<String, dynamic> json) =>
      _$AdminDriverFromJson(json);

  Map<String, dynamic> toJson() => _$AdminDriverToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum AdminDriverStatusEnum {
  @JsonValue(r'active')
  active(r'active'),
  @JsonValue(r'blocked')
  blocked(r'blocked'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const AdminDriverStatusEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

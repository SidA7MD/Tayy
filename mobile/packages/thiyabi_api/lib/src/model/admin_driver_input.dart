//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_driver_input.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminDriverInput {
  /// Returns a new [AdminDriverInput] instance.
  AdminDriverInput({
    required this.fullName,

    required this.phone,

    required this.vehicle,

    this.plate,

    required this.zoneIds,

    this.cashLimit,

    this.status,
  });

  @JsonKey(name: r'fullName', required: true, includeIfNull: false)
  final String fullName;

  @JsonKey(name: r'phone', required: true, includeIfNull: false)
  final String phone;

  @JsonKey(name: r'vehicle', required: true, includeIfNull: false)
  final String vehicle;

  @JsonKey(name: r'plate', required: false, includeIfNull: false)
  final String? plate;

  @JsonKey(name: r'zoneIds', required: true, includeIfNull: false)
  final List<String> zoneIds;

  // minimum: 0
  @JsonKey(name: r'cashLimit', required: false, includeIfNull: false)
  final int? cashLimit;

  @JsonKey(
    name: r'status',
    required: false,
    includeIfNull: false,
    unknownEnumValue: AdminDriverInputStatusEnum.unknownDefaultOpenApi,
  )
  final AdminDriverInputStatusEnum? status;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminDriverInput &&
          other.fullName == fullName &&
          other.phone == phone &&
          other.vehicle == vehicle &&
          other.plate == plate &&
          other.zoneIds == zoneIds &&
          other.cashLimit == cashLimit &&
          other.status == status;

  @override
  int get hashCode =>
      fullName.hashCode +
      phone.hashCode +
      vehicle.hashCode +
      (plate == null ? 0 : plate.hashCode) +
      zoneIds.hashCode +
      cashLimit.hashCode +
      status.hashCode;

  factory AdminDriverInput.fromJson(Map<String, dynamic> json) =>
      _$AdminDriverInputFromJson(json);

  Map<String, dynamic> toJson() => _$AdminDriverInputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum AdminDriverInputStatusEnum {
  @JsonValue(r'active')
  active(r'active'),
  @JsonValue(r'blocked')
  blocked(r'blocked'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const AdminDriverInputStatusEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'driver_me.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class DriverMe {
  /// Returns a new [DriverMe] instance.
  DriverMe({
    required this.id,

    required this.fullName,

    required this.phone,

    required this.vehicle,

    required this.onDuty,

    required this.cashLimit,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'fullName', required: true, includeIfNull: false)
  final String fullName;

  @JsonKey(name: r'phone', required: true, includeIfNull: false)
  final String phone;

  @JsonKey(name: r'vehicle', required: true, includeIfNull: false)
  final String vehicle;

  @JsonKey(name: r'onDuty', required: true, includeIfNull: false)
  final bool onDuty;

  // minimum: 0
  @JsonKey(name: r'cashLimit', required: true, includeIfNull: false)
  final int cashLimit;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DriverMe &&
          other.id == id &&
          other.fullName == fullName &&
          other.phone == phone &&
          other.vehicle == vehicle &&
          other.onDuty == onDuty &&
          other.cashLimit == cashLimit;

  @override
  int get hashCode =>
      id.hashCode +
      fullName.hashCode +
      phone.hashCode +
      vehicle.hashCode +
      onDuty.hashCode +
      cashLimit.hashCode;

  factory DriverMe.fromJson(Map<String, dynamic> json) =>
      _$DriverMeFromJson(json);

  Map<String, dynamic> toJson() => _$DriverMeToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

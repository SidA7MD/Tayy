//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'driver_option.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class DriverOption {
  /// Returns a new [DriverOption] instance.
  DriverOption({
    required this.id,

    required this.name,

    required this.onDuty,

    required this.stopsThatDay,

    required this.servesZone,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  @JsonKey(name: r'onDuty', required: true, includeIfNull: false)
  final bool onDuty;

  @JsonKey(name: r'stopsThatDay', required: true, includeIfNull: false)
  final int stopsThatDay;

  @JsonKey(name: r'servesZone', required: true, includeIfNull: false)
  final bool servesZone;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DriverOption &&
          other.id == id &&
          other.name == name &&
          other.onDuty == onDuty &&
          other.stopsThatDay == stopsThatDay &&
          other.servesZone == servesZone;

  @override
  int get hashCode =>
      id.hashCode +
      name.hashCode +
      onDuty.hashCode +
      stopsThatDay.hashCode +
      servesZone.hashCode;

  factory DriverOption.fromJson(Map<String, dynamic> json) =>
      _$DriverOptionFromJson(json);

  Map<String, dynamic> toJson() => _$DriverOptionToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

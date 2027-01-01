//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:thiyabi_api/src/model/driver_mission.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'driver_day.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class DriverDay {
  /// Returns a new [DriverDay] instance.
  DriverDay({required this.day, required this.cash, required this.missions});

  @JsonKey(name: r'day', required: true, includeIfNull: false)
  final DateTime day;

  // minimum: 0
  @JsonKey(name: r'cash', required: true, includeIfNull: false)
  final int cash;

  @JsonKey(name: r'missions', required: true, includeIfNull: false)
  final List<DriverMission> missions;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DriverDay &&
          other.day == day &&
          other.cash == cash &&
          other.missions == missions;

  @override
  int get hashCode => day.hashCode + cash.hashCode + missions.hashCode;

  factory DriverDay.fromJson(Map<String, dynamic> json) =>
      _$DriverDayFromJson(json);

  Map<String, dynamic> toJson() => _$DriverDayToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

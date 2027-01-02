//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:thiyabi_api/src/model/driver_day.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'driver_history.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class DriverHistory {
  /// Returns a new [DriverHistory] instance.
  DriverHistory({
    required this.month,

    required this.missions,

    required this.cash,

    required this.days,
  });

  @JsonKey(name: r'month', required: true, includeIfNull: false)
  final String month;

  @JsonKey(name: r'missions', required: true, includeIfNull: false)
  final int missions;

  // minimum: 0
  @JsonKey(name: r'cash', required: true, includeIfNull: false)
  final int cash;

  @JsonKey(name: r'days', required: true, includeIfNull: false)
  final List<DriverDay> days;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DriverHistory &&
          other.month == month &&
          other.missions == missions &&
          other.cash == cash &&
          other.days == days;

  @override
  int get hashCode =>
      month.hashCode + missions.hashCode + cash.hashCode + days.hashCode;

  factory DriverHistory.fromJson(Map<String, dynamic> json) =>
      _$DriverHistoryFromJson(json);

  Map<String, dynamic> toJson() => _$DriverHistoryToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

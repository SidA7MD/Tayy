//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:thiyabi_api/src/model/laundry_load.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'dashboard.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Dashboard {
  /// Returns a new [Dashboard] instance.
  Dashboard({
    required this.day,

    required this.ordersToday,

    required this.byStatus,

    required this.late_,

    required this.openIssues,

    required this.revenue,

    required this.laundryCost,

    required this.margin,

    required this.cashWithDrivers,

    required this.laundries,
  });

  @JsonKey(name: r'day', required: true, includeIfNull: false)
  final DateTime day;

  @JsonKey(name: r'ordersToday', required: true, includeIfNull: false)
  final int ordersToday;

  @JsonKey(name: r'byStatus', required: true, includeIfNull: false)
  final Map<String, Object> byStatus;

  /// Past their deadline and not delivered.
  @JsonKey(name: r'late', required: true, includeIfNull: false)
  final int late_;

  @JsonKey(name: r'openIssues', required: true, includeIfNull: false)
  final int openIssues;

  // minimum: 0
  @JsonKey(name: r'revenue', required: true, includeIfNull: false)
  final int revenue;

  // minimum: 0
  @JsonKey(name: r'laundryCost', required: true, includeIfNull: false)
  final int laundryCost;

  @JsonKey(name: r'margin', required: true, includeIfNull: false)
  final int margin;

  // minimum: 0
  @JsonKey(name: r'cashWithDrivers', required: true, includeIfNull: false)
  final int cashWithDrivers;

  @JsonKey(name: r'laundries', required: true, includeIfNull: false)
  final List<LaundryLoad> laundries;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Dashboard &&
          other.day == day &&
          other.ordersToday == ordersToday &&
          other.byStatus == byStatus &&
          other.late_ == late_ &&
          other.openIssues == openIssues &&
          other.revenue == revenue &&
          other.laundryCost == laundryCost &&
          other.margin == margin &&
          other.cashWithDrivers == cashWithDrivers &&
          other.laundries == laundries;

  @override
  int get hashCode =>
      day.hashCode +
      ordersToday.hashCode +
      byStatus.hashCode +
      late_.hashCode +
      openIssues.hashCode +
      revenue.hashCode +
      laundryCost.hashCode +
      margin.hashCode +
      cashWithDrivers.hashCode +
      laundries.hashCode;

  factory Dashboard.fromJson(Map<String, dynamic> json) =>
      _$DashboardFromJson(json);

  Map<String, dynamic> toJson() => _$DashboardToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

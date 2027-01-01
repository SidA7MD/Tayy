//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'finance_summary.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class FinanceSummary {
  /// Returns a new [FinanceSummary] instance.
  FinanceSummary({
    required this.from,

    required this.to,

    required this.orders,

    required this.revenue,

    required this.laundryCost,

    required this.refunds,

    required this.cashShortage,

    required this.margin,

    required this.cashWithDrivers,

    required this.cashAtOffice,

    required this.bankilyBalance,

    required this.owedToLaundries,
  });

  @JsonKey(name: r'from', required: true, includeIfNull: false)
  final DateTime from;

  @JsonKey(name: r'to', required: true, includeIfNull: false)
  final DateTime to;

  @JsonKey(name: r'orders', required: true, includeIfNull: false)
  final int orders;

  // minimum: 0
  @JsonKey(name: r'revenue', required: true, includeIfNull: false)
  final int revenue;

  // minimum: 0
  @JsonKey(name: r'laundryCost', required: true, includeIfNull: false)
  final int laundryCost;

  // minimum: 0
  @JsonKey(name: r'refunds', required: true, includeIfNull: false)
  final int refunds;

  /// What was missing when the cash was counted.
  @JsonKey(name: r'cashShortage', required: true, includeIfNull: false)
  final int cashShortage;

  /// Revenue less the laundries, the refunds and the missing cash.
  @JsonKey(name: r'margin', required: true, includeIfNull: false)
  final int margin;

  // minimum: 0
  @JsonKey(name: r'cashWithDrivers', required: true, includeIfNull: false)
  final int cashWithDrivers;

  @JsonKey(name: r'cashAtOffice', required: true, includeIfNull: false)
  final int cashAtOffice;

  @JsonKey(name: r'bankilyBalance', required: true, includeIfNull: false)
  final int bankilyBalance;

  // minimum: 0
  @JsonKey(name: r'owedToLaundries', required: true, includeIfNull: false)
  final int owedToLaundries;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FinanceSummary &&
          other.from == from &&
          other.to == to &&
          other.orders == orders &&
          other.revenue == revenue &&
          other.laundryCost == laundryCost &&
          other.refunds == refunds &&
          other.cashShortage == cashShortage &&
          other.margin == margin &&
          other.cashWithDrivers == cashWithDrivers &&
          other.cashAtOffice == cashAtOffice &&
          other.bankilyBalance == bankilyBalance &&
          other.owedToLaundries == owedToLaundries;

  @override
  int get hashCode =>
      from.hashCode +
      to.hashCode +
      orders.hashCode +
      revenue.hashCode +
      laundryCost.hashCode +
      refunds.hashCode +
      cashShortage.hashCode +
      margin.hashCode +
      cashWithDrivers.hashCode +
      cashAtOffice.hashCode +
      bankilyBalance.hashCode +
      owedToLaundries.hashCode;

  factory FinanceSummary.fromJson(Map<String, dynamic> json) =>
      _$FinanceSummaryFromJson(json);

  Map<String, dynamic> toJson() => _$FinanceSummaryToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

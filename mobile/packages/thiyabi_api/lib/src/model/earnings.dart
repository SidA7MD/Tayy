//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:thiyabi_api/src/model/earnings_day.dart';
import 'package:thiyabi_api/src/model/payout.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'earnings.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Earnings {
  /// Returns a new [Earnings] instance.
  Earnings({
    required this.total,

    required this.nextPayoutOn,

    required this.days,

    required this.lastPayout,
  });

  // minimum: 0
  @JsonKey(name: r'total', required: true, includeIfNull: false)
  final int total;

  @JsonKey(name: r'nextPayoutOn', required: true, includeIfNull: false)
  final DateTime nextPayoutOn;

  @JsonKey(name: r'days', required: true, includeIfNull: false)
  final List<EarningsDay> days;

  @JsonKey(name: r'lastPayout', required: true, includeIfNull: true)
  final Payout? lastPayout;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Earnings &&
          other.total == total &&
          other.nextPayoutOn == nextPayoutOn &&
          other.days == days &&
          other.lastPayout == lastPayout;

  @override
  int get hashCode =>
      total.hashCode +
      nextPayoutOn.hashCode +
      days.hashCode +
      (lastPayout == null ? 0 : lastPayout.hashCode);

  factory Earnings.fromJson(Map<String, dynamic> json) =>
      _$EarningsFromJson(json);

  Map<String, dynamic> toJson() => _$EarningsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'earnings_day.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class EarningsDay {
  /// Returns a new [EarningsDay] instance.
  EarningsDay({
    required this.day,

    required this.orders,

    required this.pieces,

    required this.amount,
  });

  @JsonKey(name: r'day', required: true, includeIfNull: false)
  final DateTime day;

  @JsonKey(name: r'orders', required: true, includeIfNull: false)
  final int orders;

  @JsonKey(name: r'pieces', required: true, includeIfNull: false)
  final int pieces;

  // minimum: 0
  @JsonKey(name: r'amount', required: true, includeIfNull: false)
  final int amount;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EarningsDay &&
          other.day == day &&
          other.orders == orders &&
          other.pieces == pieces &&
          other.amount == amount;

  @override
  int get hashCode =>
      day.hashCode + orders.hashCode + pieces.hashCode + amount.hashCode;

  factory EarningsDay.fromJson(Map<String, dynamic> json) =>
      _$EarningsDayFromJson(json);

  Map<String, dynamic> toJson() => _$EarningsDayToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

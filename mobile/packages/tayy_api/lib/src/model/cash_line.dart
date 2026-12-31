//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'cash_line.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CashLine {
  /// Returns a new [CashLine] instance.
  CashLine({
    required this.orderCode,

    required this.customer,

    required this.amount,

    required this.at,
  });

  @JsonKey(name: r'orderCode', required: true, includeIfNull: false)
  final String orderCode;

  @JsonKey(name: r'customer', required: true, includeIfNull: false)
  final String customer;

  // minimum: 0
  @JsonKey(name: r'amount', required: true, includeIfNull: false)
  final int amount;

  @JsonKey(name: r'at', required: true, includeIfNull: false)
  final DateTime at;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CashLine &&
          other.orderCode == orderCode &&
          other.customer == customer &&
          other.amount == amount &&
          other.at == at;

  @override
  int get hashCode =>
      orderCode.hashCode + customer.hashCode + amount.hashCode + at.hashCode;

  factory CashLine.fromJson(Map<String, dynamic> json) =>
      _$CashLineFromJson(json);

  Map<String, dynamic> toJson() => _$CashLineToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

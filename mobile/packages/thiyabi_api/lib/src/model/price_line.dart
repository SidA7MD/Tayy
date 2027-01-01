//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:thiyabi_api/src/model/name.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'price_line.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PriceLine {
  /// Returns a new [PriceLine] instance.
  PriceLine({
    required this.category,

    required this.quantity,

    required this.unitPrice,

    required this.amount,
  });

  @JsonKey(name: r'category', required: true, includeIfNull: false)
  final Name category;

  @JsonKey(name: r'quantity', required: true, includeIfNull: false)
  final int quantity;

  // minimum: 0
  @JsonKey(name: r'unitPrice', required: true, includeIfNull: false)
  final int unitPrice;

  // minimum: 0
  @JsonKey(name: r'amount', required: true, includeIfNull: false)
  final int amount;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PriceLine &&
          other.category == category &&
          other.quantity == quantity &&
          other.unitPrice == unitPrice &&
          other.amount == amount;

  @override
  int get hashCode =>
      category.hashCode +
      quantity.hashCode +
      unitPrice.hashCode +
      amount.hashCode;

  factory PriceLine.fromJson(Map<String, dynamic> json) =>
      _$PriceLineFromJson(json);

  Map<String, dynamic> toJson() => _$PriceLineToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'price_row.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PriceRow {
  /// Returns a new [PriceRow] instance.
  PriceRow({
    required this.categoryId,

    required this.customerPrice,

    required this.laundryPrice,
  });

  @JsonKey(name: r'categoryId', required: true, includeIfNull: false)
  final String categoryId;

  // minimum: 0
  @JsonKey(name: r'customerPrice', required: true, includeIfNull: false)
  final int customerPrice;

  // minimum: 0
  @JsonKey(name: r'laundryPrice', required: true, includeIfNull: false)
  final int laundryPrice;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PriceRow &&
          other.categoryId == categoryId &&
          other.customerPrice == customerPrice &&
          other.laundryPrice == laundryPrice;

  @override
  int get hashCode =>
      categoryId.hashCode + customerPrice.hashCode + laundryPrice.hashCode;

  factory PriceRow.fromJson(Map<String, dynamic> json) =>
      _$PriceRowFromJson(json);

  Map<String, dynamic> toJson() => _$PriceRowToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

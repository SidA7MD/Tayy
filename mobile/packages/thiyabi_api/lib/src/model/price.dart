//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:thiyabi_api/src/model/price_line.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'price.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Price {
  /// Returns a new [Price] instance.
  Price({
    required this.kind,

    required this.lines,

    required this.pieces,

    required this.itemsTotal,

    required this.deliveryFee,

    required this.discount,

    required this.adjustment,

    required this.total,
  });

  /// Final once the laundry has counted.
  @JsonKey(
    name: r'kind',
    required: true,
    includeIfNull: false,
    unknownEnumValue: PriceKindEnum.unknownDefaultOpenApi,
  )
  final PriceKindEnum kind;

  @JsonKey(name: r'lines', required: true, includeIfNull: false)
  final List<PriceLine> lines;

  @JsonKey(name: r'pieces', required: true, includeIfNull: false)
  final int pieces;

  // minimum: 0
  @JsonKey(name: r'itemsTotal', required: true, includeIfNull: false)
  final int itemsTotal;

  // minimum: 0
  @JsonKey(name: r'deliveryFee', required: true, includeIfNull: false)
  final int deliveryFee;

  // minimum: 0
  @JsonKey(name: r'discount', required: true, includeIfNull: false)
  final int discount;

  @JsonKey(name: r'adjustment', required: true, includeIfNull: false)
  final int adjustment;

  // minimum: 0
  @JsonKey(name: r'total', required: true, includeIfNull: false)
  final int total;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Price &&
          other.kind == kind &&
          other.lines == lines &&
          other.pieces == pieces &&
          other.itemsTotal == itemsTotal &&
          other.deliveryFee == deliveryFee &&
          other.discount == discount &&
          other.adjustment == adjustment &&
          other.total == total;

  @override
  int get hashCode =>
      kind.hashCode +
      lines.hashCode +
      pieces.hashCode +
      itemsTotal.hashCode +
      deliveryFee.hashCode +
      discount.hashCode +
      adjustment.hashCode +
      total.hashCode;

  factory Price.fromJson(Map<String, dynamic> json) => _$PriceFromJson(json);

  Map<String, dynamic> toJson() => _$PriceToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

/// Final once the laundry has counted.
enum PriceKindEnum {
  @JsonValue(r'estimate')
  estimate(r'estimate'),
  @JsonValue(r'final')
  final_(r'final'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const PriceKindEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

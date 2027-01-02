//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:thiyabi_api/src/model/arrival.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'order_summary.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class OrderSummary {
  /// Returns a new [OrderSummary] instance.
  OrderSummary({
    required this.id,

    required this.code,

    required this.status,

    required this.bags,

    required this.pieces,

    required this.total,

    required this.placedAt,

    required this.returnBy,

    required this.arrival,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'code', required: true, includeIfNull: false)
  final String code;

  @JsonKey(
    name: r'status',
    required: true,
    includeIfNull: false,
    unknownEnumValue: OrderSummaryStatusEnum.unknownDefaultOpenApi,
  )
  final OrderSummaryStatusEnum status;

  @JsonKey(name: r'bags', required: true, includeIfNull: false)
  final int bags;

  @JsonKey(name: r'pieces', required: true, includeIfNull: true)
  final int? pieces;

  // minimum: 0
  @JsonKey(name: r'total', required: true, includeIfNull: true)
  final int? total;

  @JsonKey(name: r'placedAt', required: true, includeIfNull: false)
  final DateTime placedAt;

  @JsonKey(name: r'returnBy', required: true, includeIfNull: false)
  final DateTime returnBy;

  @JsonKey(name: r'arrival', required: true, includeIfNull: true)
  final Arrival? arrival;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OrderSummary &&
          other.id == id &&
          other.code == code &&
          other.status == status &&
          other.bags == bags &&
          other.pieces == pieces &&
          other.total == total &&
          other.placedAt == placedAt &&
          other.returnBy == returnBy &&
          other.arrival == arrival;

  @override
  int get hashCode =>
      id.hashCode +
      code.hashCode +
      status.hashCode +
      bags.hashCode +
      (pieces == null ? 0 : pieces.hashCode) +
      (total == null ? 0 : total.hashCode) +
      placedAt.hashCode +
      returnBy.hashCode +
      (arrival == null ? 0 : arrival.hashCode);

  factory OrderSummary.fromJson(Map<String, dynamic> json) =>
      _$OrderSummaryFromJson(json);

  Map<String, dynamic> toJson() => _$OrderSummaryToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum OrderSummaryStatusEnum {
  @JsonValue(r'placed')
  placed(r'placed'),
  @JsonValue(r'dispatched')
  dispatched(r'dispatched'),
  @JsonValue(r'pickup_en_route')
  pickupEnRoute(r'pickup_en_route'),
  @JsonValue(r'picked_up')
  pickedUp(r'picked_up'),
  @JsonValue(r'at_laundry')
  atLaundry(r'at_laundry'),
  @JsonValue(r'washing')
  washing(r'washing'),
  @JsonValue(r'ready')
  ready(r'ready'),
  @JsonValue(r'out_for_delivery')
  outForDelivery(r'out_for_delivery'),
  @JsonValue(r'delivered')
  delivered(r'delivered'),
  @JsonValue(r'cancelled')
  cancelled(r'cancelled'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const OrderSummaryStatusEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

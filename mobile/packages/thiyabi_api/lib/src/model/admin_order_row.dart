//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_order_row.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminOrderRow {
  /// Returns a new [AdminOrderRow] instance.
  AdminOrderRow({
    required this.id,

    required this.code,

    required this.customer,

    required this.bags,

    required this.laundry,

    required this.total,

    required this.totalIsFinal,

    required this.status,

    required this.onHold,

    required this.late_,

    required this.lateReason,

    required this.placedAt,

    required this.pickupFrom,

    required this.pickupTo,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'code', required: true, includeIfNull: false)
  final String code;

  @JsonKey(name: r'customer', required: true, includeIfNull: false)
  final String customer;

  @JsonKey(name: r'bags', required: true, includeIfNull: false)
  final int bags;

  @JsonKey(name: r'laundry', required: true, includeIfNull: true)
  final String? laundry;

  /// Estimate until counted.
  // minimum: 0
  @JsonKey(name: r'total', required: true, includeIfNull: true)
  final int? total;

  @JsonKey(name: r'totalIsFinal', required: true, includeIfNull: false)
  final bool totalIsFinal;

  @JsonKey(
    name: r'status',
    required: true,
    includeIfNull: false,
    unknownEnumValue: AdminOrderRowStatusEnum.unknownDefaultOpenApi,
  )
  final AdminOrderRowStatusEnum status;

  @JsonKey(name: r'onHold', required: true, includeIfNull: false)
  final bool onHold;

  @JsonKey(name: r'late', required: true, includeIfNull: false)
  final bool late_;

  /// Why it is late, the one to act on first. Null when it is not.
  @JsonKey(
    name: r'lateReason',
    required: true,
    includeIfNull: true,
    unknownEnumValue: AdminOrderRowLateReasonEnum.unknownDefaultOpenApi,
  )
  final AdminOrderRowLateReasonEnum? lateReason;

  @JsonKey(name: r'placedAt', required: true, includeIfNull: false)
  final DateTime placedAt;

  @JsonKey(name: r'pickupFrom', required: true, includeIfNull: false)
  final DateTime pickupFrom;

  @JsonKey(name: r'pickupTo', required: true, includeIfNull: false)
  final DateTime pickupTo;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminOrderRow &&
          other.id == id &&
          other.code == code &&
          other.customer == customer &&
          other.bags == bags &&
          other.laundry == laundry &&
          other.total == total &&
          other.totalIsFinal == totalIsFinal &&
          other.status == status &&
          other.onHold == onHold &&
          other.late_ == late_ &&
          other.lateReason == lateReason &&
          other.placedAt == placedAt &&
          other.pickupFrom == pickupFrom &&
          other.pickupTo == pickupTo;

  @override
  int get hashCode =>
      id.hashCode +
      code.hashCode +
      customer.hashCode +
      bags.hashCode +
      (laundry == null ? 0 : laundry.hashCode) +
      (total == null ? 0 : total.hashCode) +
      totalIsFinal.hashCode +
      status.hashCode +
      onHold.hashCode +
      late_.hashCode +
      (lateReason == null ? 0 : lateReason.hashCode) +
      placedAt.hashCode +
      pickupFrom.hashCode +
      pickupTo.hashCode;

  factory AdminOrderRow.fromJson(Map<String, dynamic> json) =>
      _$AdminOrderRowFromJson(json);

  Map<String, dynamic> toJson() => _$AdminOrderRowToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum AdminOrderRowStatusEnum {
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

  const AdminOrderRowStatusEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

/// Why it is late, the one to act on first. Null when it is not.
enum AdminOrderRowLateReasonEnum {
  @JsonValue(r'no_driver')
  noDriver(r'no_driver'),
  @JsonValue(r'not_dispatched')
  notDispatched(r'not_dispatched'),
  @JsonValue(r'not_collected')
  notCollected(r'not_collected'),
  @JsonValue(r'not_received')
  notReceived(r'not_received'),
  @JsonValue(r'not_ready')
  notReady(r'not_ready'),
  @JsonValue(r'not_returned')
  notReturned(r'not_returned'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const AdminOrderRowLateReasonEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:thiyabi_api/src/model/address.dart';
import 'package:thiyabi_api/src/model/price.dart';
import 'package:thiyabi_api/src/model/arrival.dart';
import 'package:thiyabi_api/src/model/timeline_step.dart';
import 'package:thiyabi_api/src/model/slot.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'customer_order.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CustomerOrder {
  /// Returns a new [CustomerOrder] instance.
  CustomerOrder({
    required this.id,

    required this.code,

    required this.status,

    required this.onHold,

    required this.bags,

    required this.separateWhites,

    required this.lightStarch,

    required this.pickup,

    required this.returnBy,

    required this.address,

    required this.price,

    required this.timeline,

    required this.pickupCode,

    required this.paymentMethod,

    required this.paymentStatus,

    required this.actions,

    required this.placedAt,

    required this.deliveredAt,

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
    unknownEnumValue: CustomerOrderStatusEnum.unknownDefaultOpenApi,
  )
  final CustomerOrderStatusEnum status;

  @JsonKey(name: r'onHold', required: true, includeIfNull: false)
  final bool onHold;

  @JsonKey(name: r'bags', required: true, includeIfNull: false)
  final int bags;

  @JsonKey(name: r'separateWhites', required: true, includeIfNull: false)
  final bool separateWhites;

  @JsonKey(name: r'lightStarch', required: true, includeIfNull: false)
  final bool lightStarch;

  @JsonKey(name: r'pickup', required: true, includeIfNull: false)
  final Slot pickup;

  @JsonKey(name: r'returnBy', required: true, includeIfNull: false)
  final DateTime returnBy;

  @JsonKey(name: r'address', required: true, includeIfNull: false)
  final Address address;

  @JsonKey(name: r'price', required: true, includeIfNull: true)
  final Price? price;

  @JsonKey(name: r'timeline', required: true, includeIfNull: false)
  final List<TimelineStep> timeline;

  /// Present until the bags are collected.
  @JsonKey(name: r'pickupCode', required: true, includeIfNull: true)
  final String? pickupCode;

  @JsonKey(
    name: r'paymentMethod',
    required: true,
    includeIfNull: false,
    unknownEnumValue: CustomerOrderPaymentMethodEnum.unknownDefaultOpenApi,
  )
  final CustomerOrderPaymentMethodEnum paymentMethod;

  @JsonKey(
    name: r'paymentStatus',
    required: true,
    includeIfNull: false,
    unknownEnumValue: CustomerOrderPaymentStatusEnum.unknownDefaultOpenApi,
  )
  final CustomerOrderPaymentStatusEnum paymentStatus;

  /// Buttons to show now: cancel, change_slot, change_address, track, pay_bankily, confirm_receipt, report_issue, rate, reorder.
  @JsonKey(name: r'actions', required: true, includeIfNull: false)
  final List<String> actions;

  @JsonKey(name: r'placedAt', required: true, includeIfNull: false)
  final DateTime placedAt;

  @JsonKey(name: r'deliveredAt', required: true, includeIfNull: true)
  final DateTime? deliveredAt;

  @JsonKey(name: r'arrival', required: true, includeIfNull: true)
  final Arrival? arrival;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CustomerOrder &&
          other.id == id &&
          other.code == code &&
          other.status == status &&
          other.onHold == onHold &&
          other.bags == bags &&
          other.separateWhites == separateWhites &&
          other.lightStarch == lightStarch &&
          other.pickup == pickup &&
          other.returnBy == returnBy &&
          other.address == address &&
          other.price == price &&
          other.timeline == timeline &&
          other.pickupCode == pickupCode &&
          other.paymentMethod == paymentMethod &&
          other.paymentStatus == paymentStatus &&
          other.actions == actions &&
          other.placedAt == placedAt &&
          other.deliveredAt == deliveredAt &&
          other.arrival == arrival;

  @override
  int get hashCode =>
      id.hashCode +
      code.hashCode +
      status.hashCode +
      onHold.hashCode +
      bags.hashCode +
      separateWhites.hashCode +
      lightStarch.hashCode +
      pickup.hashCode +
      returnBy.hashCode +
      address.hashCode +
      (price == null ? 0 : price.hashCode) +
      timeline.hashCode +
      (pickupCode == null ? 0 : pickupCode.hashCode) +
      paymentMethod.hashCode +
      paymentStatus.hashCode +
      actions.hashCode +
      placedAt.hashCode +
      (deliveredAt == null ? 0 : deliveredAt.hashCode) +
      (arrival == null ? 0 : arrival.hashCode);

  factory CustomerOrder.fromJson(Map<String, dynamic> json) =>
      _$CustomerOrderFromJson(json);

  Map<String, dynamic> toJson() => _$CustomerOrderToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum CustomerOrderStatusEnum {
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

  const CustomerOrderStatusEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum CustomerOrderPaymentMethodEnum {
  @JsonValue(r'cash')
  cash(r'cash'),
  @JsonValue(r'bankily')
  bankily(r'bankily'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const CustomerOrderPaymentMethodEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum CustomerOrderPaymentStatusEnum {
  @JsonValue(r'unpaid')
  unpaid(r'unpaid'),
  @JsonValue(r'pending')
  pending(r'pending'),
  @JsonValue(r'paid')
  paid(r'paid'),
  @JsonValue(r'part_refunded')
  partRefunded(r'part_refunded'),
  @JsonValue(r'refunded')
  refunded(r'refunded'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const CustomerOrderPaymentStatusEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

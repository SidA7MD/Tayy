//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:thiyabi_api/src/model/address.dart';
import 'package:thiyabi_api/src/model/price.dart';
import 'package:thiyabi_api/src/model/payment.dart';
import 'package:thiyabi_api/src/model/laundry_load.dart';
import 'package:thiyabi_api/src/model/contact.dart';
import 'package:thiyabi_api/src/model/order_problem.dart';
import 'package:thiyabi_api/src/model/slot.dart';
import 'package:thiyabi_api/src/model/issue.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_order.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminOrder {
  /// Returns a new [AdminOrder] instance.
  AdminOrder({
    required this.id,

    required this.code,

    required this.status,

    required this.onHold,

    required this.source_,

    required this.customer,

    required this.address,

    required this.pickup,

    required this.returnBy,

    required this.laundryDueAt,

    required this.bagLetters,

    required this.driver,

    required this.laundry,

    required this.price,

    required this.laundryCost,

    required this.margin,

    required this.paymentStatus,

    required this.payments,

    required this.issues,

    required this.pickupCode,

    required this.actions,

    required this.version,

    required this.problems,

    required this.lateReason,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'code', required: true, includeIfNull: false)
  final String code;

  @JsonKey(
    name: r'status',
    required: true,
    includeIfNull: false,
    unknownEnumValue: AdminOrderStatusEnum.unknownDefaultOpenApi,
  )
  final AdminOrderStatusEnum status;

  @JsonKey(name: r'onHold', required: true, includeIfNull: false)
  final bool onHold;

  @JsonKey(
    name: r'source',
    required: true,
    includeIfNull: false,
    unknownEnumValue: AdminOrderSource_Enum.unknownDefaultOpenApi,
  )
  final AdminOrderSource_Enum source_;

  @JsonKey(name: r'customer', required: true, includeIfNull: false)
  final Contact customer;

  @JsonKey(name: r'address', required: true, includeIfNull: false)
  final Address address;

  @JsonKey(name: r'pickup', required: true, includeIfNull: false)
  final Slot pickup;

  @JsonKey(name: r'returnBy', required: true, includeIfNull: false)
  final DateTime returnBy;

  @JsonKey(name: r'laundryDueAt', required: true, includeIfNull: false)
  final DateTime laundryDueAt;

  @JsonKey(name: r'bagLetters', required: true, includeIfNull: false)
  final List<String> bagLetters;

  @JsonKey(name: r'driver', required: true, includeIfNull: true)
  final String? driver;

  @JsonKey(name: r'laundry', required: true, includeIfNull: true)
  final LaundryLoad? laundry;

  @JsonKey(name: r'price', required: true, includeIfNull: true)
  final Price? price;

  // minimum: 0
  @JsonKey(name: r'laundryCost', required: true, includeIfNull: true)
  final int? laundryCost;

  @JsonKey(name: r'margin', required: true, includeIfNull: true)
  final int? margin;

  @JsonKey(name: r'paymentStatus', required: true, includeIfNull: false)
  final String paymentStatus;

  @JsonKey(name: r'payments', required: true, includeIfNull: false)
  final List<Payment> payments;

  @JsonKey(name: r'issues', required: true, includeIfNull: false)
  final List<Issue> issues;

  /// Until the bags are collected, for whoever may take an order by phone. Read it to a customer who has no app.
  @JsonKey(name: r'pickupCode', required: true, includeIfNull: true)
  final String? pickupCode;

  @JsonKey(name: r'actions', required: true, includeIfNull: false)
  final List<String> actions;

  /// Send it back in If-Match when you change the order.
  @JsonKey(name: r'version', required: true, includeIfNull: false)
  final String version;

  @JsonKey(name: r'problems', required: true, includeIfNull: false)
  final List<OrderProblem> problems;

  /// Why it is late, the one to act on first. Null when it is not.
  @JsonKey(
    name: r'lateReason',
    required: true,
    includeIfNull: true,
    unknownEnumValue: AdminOrderLateReasonEnum.unknownDefaultOpenApi,
  )
  final AdminOrderLateReasonEnum? lateReason;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminOrder &&
          other.id == id &&
          other.code == code &&
          other.status == status &&
          other.onHold == onHold &&
          other.source_ == source_ &&
          other.customer == customer &&
          other.address == address &&
          other.pickup == pickup &&
          other.returnBy == returnBy &&
          other.laundryDueAt == laundryDueAt &&
          other.bagLetters == bagLetters &&
          other.driver == driver &&
          other.laundry == laundry &&
          other.price == price &&
          other.laundryCost == laundryCost &&
          other.margin == margin &&
          other.paymentStatus == paymentStatus &&
          other.payments == payments &&
          other.issues == issues &&
          other.pickupCode == pickupCode &&
          other.actions == actions &&
          other.version == version &&
          other.problems == problems &&
          other.lateReason == lateReason;

  @override
  int get hashCode =>
      id.hashCode +
      code.hashCode +
      status.hashCode +
      onHold.hashCode +
      source_.hashCode +
      customer.hashCode +
      address.hashCode +
      pickup.hashCode +
      returnBy.hashCode +
      laundryDueAt.hashCode +
      bagLetters.hashCode +
      (driver == null ? 0 : driver.hashCode) +
      (laundry == null ? 0 : laundry.hashCode) +
      (price == null ? 0 : price.hashCode) +
      (laundryCost == null ? 0 : laundryCost.hashCode) +
      (margin == null ? 0 : margin.hashCode) +
      paymentStatus.hashCode +
      payments.hashCode +
      issues.hashCode +
      (pickupCode == null ? 0 : pickupCode.hashCode) +
      actions.hashCode +
      version.hashCode +
      problems.hashCode +
      (lateReason == null ? 0 : lateReason.hashCode);

  factory AdminOrder.fromJson(Map<String, dynamic> json) =>
      _$AdminOrderFromJson(json);

  Map<String, dynamic> toJson() => _$AdminOrderToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum AdminOrderStatusEnum {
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

  const AdminOrderStatusEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum AdminOrderSource_Enum {
  @JsonValue(r'app')
  app(r'app'),
  @JsonValue(r'phone')
  phone(r'phone'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const AdminOrderSource_Enum(this.value);

  final String value;

  @override
  String toString() => value;
}

/// Why it is late, the one to act on first. Null when it is not.
enum AdminOrderLateReasonEnum {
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

  const AdminOrderLateReasonEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

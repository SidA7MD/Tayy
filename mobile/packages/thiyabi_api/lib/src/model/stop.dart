//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:thiyabi_api/src/model/contact.dart';
import 'package:thiyabi_api/src/model/point.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'stop.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Stop {
  /// Returns a new [Stop] instance.
  Stop({
    required this.id,

    required this.type,

    required this.status,

    required this.orderId,

    required this.orderCode,

    required this.contact,

    required this.line,

    required this.note,

    required this.location,

    required this.from,

    required this.to,

    required this.bagLetters,

    required this.expectedBags,

    required this.pieces,

    required this.codeRequired,

    required this.laundryDueAt,

    required this.amountDue,

    required this.paymentMethod,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(
    name: r'type',
    required: true,
    includeIfNull: false,
    unknownEnumValue: StopTypeEnum.unknownDefaultOpenApi,
  )
  final StopTypeEnum type;

  @JsonKey(
    name: r'status',
    required: true,
    includeIfNull: false,
    unknownEnumValue: StopStatusEnum.unknownDefaultOpenApi,
  )
  final StopStatusEnum status;

  @JsonKey(name: r'orderId', required: true, includeIfNull: false)
  final String orderId;

  @JsonKey(name: r'orderCode', required: true, includeIfNull: false)
  final String orderCode;

  @JsonKey(name: r'contact', required: true, includeIfNull: false)
  final Contact contact;

  @JsonKey(name: r'line', required: true, includeIfNull: false)
  final String line;

  @JsonKey(name: r'note', required: true, includeIfNull: true)
  final String? note;

  @JsonKey(name: r'location', required: true, includeIfNull: false)
  final Point location;

  @JsonKey(name: r'from', required: true, includeIfNull: true)
  final DateTime? from;

  @JsonKey(name: r'to', required: true, includeIfNull: true)
  final DateTime? to;

  /// Empty before pickup.
  @JsonKey(name: r'bagLetters', required: true, includeIfNull: false)
  final List<String> bagLetters;

  @JsonKey(name: r'expectedBags', required: true, includeIfNull: false)
  final int expectedBags;

  @JsonKey(name: r'pieces', required: true, includeIfNull: true)
  final int? pieces;

  @JsonKey(name: r'codeRequired', required: true, includeIfNull: false)
  final bool codeRequired;

  @JsonKey(name: r'laundryDueAt', required: true, includeIfNull: true)
  final DateTime? laundryDueAt;

  /// On a delivery: 0 when already paid in the app.
  // minimum: 0
  @JsonKey(name: r'amountDue', required: true, includeIfNull: true)
  final int? amountDue;

  @JsonKey(
    name: r'paymentMethod',
    required: true,
    includeIfNull: true,
    unknownEnumValue: StopPaymentMethodEnum.unknownDefaultOpenApi,
  )
  final StopPaymentMethodEnum? paymentMethod;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Stop &&
          other.id == id &&
          other.type == type &&
          other.status == status &&
          other.orderId == orderId &&
          other.orderCode == orderCode &&
          other.contact == contact &&
          other.line == line &&
          other.note == note &&
          other.location == location &&
          other.from == from &&
          other.to == to &&
          other.bagLetters == bagLetters &&
          other.expectedBags == expectedBags &&
          other.pieces == pieces &&
          other.codeRequired == codeRequired &&
          other.laundryDueAt == laundryDueAt &&
          other.amountDue == amountDue &&
          other.paymentMethod == paymentMethod;

  @override
  int get hashCode =>
      id.hashCode +
      type.hashCode +
      status.hashCode +
      orderId.hashCode +
      orderCode.hashCode +
      contact.hashCode +
      line.hashCode +
      (note == null ? 0 : note.hashCode) +
      location.hashCode +
      (from == null ? 0 : from.hashCode) +
      (to == null ? 0 : to.hashCode) +
      bagLetters.hashCode +
      expectedBags.hashCode +
      (pieces == null ? 0 : pieces.hashCode) +
      codeRequired.hashCode +
      (laundryDueAt == null ? 0 : laundryDueAt.hashCode) +
      (amountDue == null ? 0 : amountDue.hashCode) +
      (paymentMethod == null ? 0 : paymentMethod.hashCode);

  factory Stop.fromJson(Map<String, dynamic> json) => _$StopFromJson(json);

  Map<String, dynamic> toJson() => _$StopToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum StopTypeEnum {
  @JsonValue(r'pickup')
  pickup(r'pickup'),
  @JsonValue(r'laundry_dropoff')
  laundryDropoff(r'laundry_dropoff'),
  @JsonValue(r'laundry_collect')
  laundryCollect(r'laundry_collect'),
  @JsonValue(r'delivery')
  delivery(r'delivery'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const StopTypeEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum StopStatusEnum {
  @JsonValue(r'pending')
  pending(r'pending'),
  @JsonValue(r'en_route')
  enRoute(r'en_route'),
  @JsonValue(r'arrived')
  arrived(r'arrived'),
  @JsonValue(r'handed_over')
  handedOver(r'handed_over'),
  @JsonValue(r'done')
  done(r'done'),
  @JsonValue(r'failed')
  failed(r'failed'),
  @JsonValue(r'cancelled')
  cancelled(r'cancelled'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const StopStatusEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum StopPaymentMethodEnum {
  @JsonValue(r'cash')
  cash(r'cash'),
  @JsonValue(r'bankily')
  bankily(r'bankily'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const StopPaymentMethodEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

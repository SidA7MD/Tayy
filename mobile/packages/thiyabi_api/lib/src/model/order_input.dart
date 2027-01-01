//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:thiyabi_api/src/model/item_input.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'order_input.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class OrderInput {
  /// Returns a new [OrderInput] instance.
  OrderInput({
    required this.slotId,

    required this.addressId,

    required this.bags,

    this.estimate,

    this.separateWhites,

    this.lightStarch,

    this.driverNote,

    this.note,

    required this.paymentMethod,
  });

  @JsonKey(name: r'slotId', required: true, includeIfNull: false)
  final String slotId;

  @JsonKey(name: r'addressId', required: true, includeIfNull: false)
  final String addressId;

  /// 1 to 20.
  @JsonKey(name: r'bags', required: true, includeIfNull: false)
  final int bags;

  /// Optional: the customer may leave it out.
  @JsonKey(name: r'estimate', required: false, includeIfNull: false)
  final List<ItemInput>? estimate;

  @JsonKey(name: r'separateWhites', required: false, includeIfNull: false)
  final bool? separateWhites;

  @JsonKey(name: r'lightStarch', required: false, includeIfNull: false)
  final bool? lightStarch;

  @JsonKey(name: r'driverNote', required: false, includeIfNull: false)
  final String? driverNote;

  @JsonKey(name: r'note', required: false, includeIfNull: false)
  final String? note;

  @JsonKey(
    name: r'paymentMethod',
    required: true,
    includeIfNull: false,
    unknownEnumValue: OrderInputPaymentMethodEnum.unknownDefaultOpenApi,
  )
  final OrderInputPaymentMethodEnum paymentMethod;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OrderInput &&
          other.slotId == slotId &&
          other.addressId == addressId &&
          other.bags == bags &&
          other.estimate == estimate &&
          other.separateWhites == separateWhites &&
          other.lightStarch == lightStarch &&
          other.driverNote == driverNote &&
          other.note == note &&
          other.paymentMethod == paymentMethod;

  @override
  int get hashCode =>
      slotId.hashCode +
      addressId.hashCode +
      bags.hashCode +
      estimate.hashCode +
      separateWhites.hashCode +
      lightStarch.hashCode +
      (driverNote == null ? 0 : driverNote.hashCode) +
      (note == null ? 0 : note.hashCode) +
      paymentMethod.hashCode;

  factory OrderInput.fromJson(Map<String, dynamic> json) =>
      _$OrderInputFromJson(json);

  Map<String, dynamic> toJson() => _$OrderInputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum OrderInputPaymentMethodEnum {
  @JsonValue(r'cash')
  cash(r'cash'),
  @JsonValue(r'bankily')
  bankily(r'bankily'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const OrderInputPaymentMethodEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

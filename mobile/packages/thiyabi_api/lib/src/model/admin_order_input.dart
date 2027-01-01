//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:thiyabi_api/src/model/item_input.dart';
import 'package:thiyabi_api/src/model/address_input.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_order_input.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminOrderInput {
  /// Returns a new [AdminOrderInput] instance.
  AdminOrderInput({
    required this.customerName,

    required this.customerPhone,

    required this.address,

    required this.slotId,

    required this.bags,

    this.estimate,

    this.separateWhites,

    this.lightStarch,

    required this.paymentMethod,
  });

  @JsonKey(name: r'customerName', required: true, includeIfNull: false)
  final String customerName;

  @JsonKey(name: r'customerPhone', required: true, includeIfNull: false)
  final String customerPhone;

  @JsonKey(name: r'address', required: true, includeIfNull: false)
  final AddressInput address;

  @JsonKey(name: r'slotId', required: true, includeIfNull: false)
  final String slotId;

  @JsonKey(name: r'bags', required: true, includeIfNull: false)
  final int bags;

  @JsonKey(name: r'estimate', required: false, includeIfNull: false)
  final List<ItemInput>? estimate;

  @JsonKey(name: r'separateWhites', required: false, includeIfNull: false)
  final bool? separateWhites;

  @JsonKey(name: r'lightStarch', required: false, includeIfNull: false)
  final bool? lightStarch;

  @JsonKey(
    name: r'paymentMethod',
    required: true,
    includeIfNull: false,
    unknownEnumValue: AdminOrderInputPaymentMethodEnum.unknownDefaultOpenApi,
  )
  final AdminOrderInputPaymentMethodEnum paymentMethod;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminOrderInput &&
          other.customerName == customerName &&
          other.customerPhone == customerPhone &&
          other.address == address &&
          other.slotId == slotId &&
          other.bags == bags &&
          other.estimate == estimate &&
          other.separateWhites == separateWhites &&
          other.lightStarch == lightStarch &&
          other.paymentMethod == paymentMethod;

  @override
  int get hashCode =>
      customerName.hashCode +
      customerPhone.hashCode +
      address.hashCode +
      slotId.hashCode +
      bags.hashCode +
      estimate.hashCode +
      separateWhites.hashCode +
      lightStarch.hashCode +
      paymentMethod.hashCode;

  factory AdminOrderInput.fromJson(Map<String, dynamic> json) =>
      _$AdminOrderInputFromJson(json);

  Map<String, dynamic> toJson() => _$AdminOrderInputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum AdminOrderInputPaymentMethodEnum {
  @JsonValue(r'cash')
  cash(r'cash'),
  @JsonValue(r'bankily')
  bankily(r'bankily'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const AdminOrderInputPaymentMethodEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'order_change.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class OrderChange {
  /// Returns a new [OrderChange] instance.
  OrderChange({
    this.slotId,

    this.addressId,

    this.driverNote,

    this.paymentMethod,
  });

  @JsonKey(name: r'slotId', required: false, includeIfNull: false)
  final String? slotId;

  @JsonKey(name: r'addressId', required: false, includeIfNull: false)
  final String? addressId;

  @JsonKey(name: r'driverNote', required: false, includeIfNull: false)
  final String? driverNote;

  @JsonKey(
    name: r'paymentMethod',
    required: false,
    includeIfNull: false,
    unknownEnumValue: OrderChangePaymentMethodEnum.unknownDefaultOpenApi,
  )
  final OrderChangePaymentMethodEnum? paymentMethod;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OrderChange &&
          other.slotId == slotId &&
          other.addressId == addressId &&
          other.driverNote == driverNote &&
          other.paymentMethod == paymentMethod;

  @override
  int get hashCode =>
      slotId.hashCode +
      addressId.hashCode +
      (driverNote == null ? 0 : driverNote.hashCode) +
      paymentMethod.hashCode;

  factory OrderChange.fromJson(Map<String, dynamic> json) =>
      _$OrderChangeFromJson(json);

  Map<String, dynamic> toJson() => _$OrderChangeToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum OrderChangePaymentMethodEnum {
  @JsonValue(r'cash')
  cash(r'cash'),
  @JsonValue(r'bankily')
  bankily(r'bankily'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const OrderChangePaymentMethodEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

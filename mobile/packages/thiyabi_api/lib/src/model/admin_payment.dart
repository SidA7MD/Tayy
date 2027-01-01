//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'admin_payment.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminPayment {
  /// Returns a new [AdminPayment] instance.
  AdminPayment({
    required this.id,

    required this.orderCode,

    required this.customer,

    required this.method,

    required this.channel,

    required this.amount,

    required this.reference,

    required this.status,

    required this.createdAt,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'orderCode', required: true, includeIfNull: false)
  final String orderCode;

  @JsonKey(name: r'customer', required: true, includeIfNull: false)
  final String customer;

  @JsonKey(
    name: r'method',
    required: true,
    includeIfNull: false,
    unknownEnumValue: AdminPaymentMethodEnum.unknownDefaultOpenApi,
  )
  final AdminPaymentMethodEnum method;

  @JsonKey(
    name: r'channel',
    required: true,
    includeIfNull: false,
    unknownEnumValue: AdminPaymentChannelEnum.unknownDefaultOpenApi,
  )
  final AdminPaymentChannelEnum channel;

  // minimum: 0
  @JsonKey(name: r'amount', required: true, includeIfNull: false)
  final int amount;

  @JsonKey(name: r'reference', required: true, includeIfNull: true)
  final String? reference;

  @JsonKey(name: r'status', required: true, includeIfNull: false)
  final String status;

  @JsonKey(name: r'createdAt', required: true, includeIfNull: false)
  final DateTime createdAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminPayment &&
          other.id == id &&
          other.orderCode == orderCode &&
          other.customer == customer &&
          other.method == method &&
          other.channel == channel &&
          other.amount == amount &&
          other.reference == reference &&
          other.status == status &&
          other.createdAt == createdAt;

  @override
  int get hashCode =>
      id.hashCode +
      orderCode.hashCode +
      customer.hashCode +
      method.hashCode +
      channel.hashCode +
      amount.hashCode +
      (reference == null ? 0 : reference.hashCode) +
      status.hashCode +
      createdAt.hashCode;

  factory AdminPayment.fromJson(Map<String, dynamic> json) =>
      _$AdminPaymentFromJson(json);

  Map<String, dynamic> toJson() => _$AdminPaymentToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum AdminPaymentMethodEnum {
  @JsonValue(r'cash')
  cash(r'cash'),
  @JsonValue(r'bankily')
  bankily(r'bankily'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const AdminPaymentMethodEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum AdminPaymentChannelEnum {
  @JsonValue(r'door')
  door(r'door'),
  @JsonValue(r'in_app')
  inApp(r'in_app'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const AdminPaymentChannelEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

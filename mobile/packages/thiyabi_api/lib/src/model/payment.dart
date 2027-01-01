//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'payment.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Payment {
  /// Returns a new [Payment] instance.
  Payment({
    required this.id,

    required this.method,

    required this.amount,

    required this.status,

    required this.reference,

    required this.failureCode,

    required this.createdAt,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(
    name: r'method',
    required: true,
    includeIfNull: false,
    unknownEnumValue: PaymentMethodEnum.unknownDefaultOpenApi,
  )
  final PaymentMethodEnum method;

  // minimum: 0
  @JsonKey(name: r'amount', required: true, includeIfNull: false)
  final int amount;

  @JsonKey(
    name: r'status',
    required: true,
    includeIfNull: false,
    unknownEnumValue: PaymentStatusEnum.unknownDefaultOpenApi,
  )
  final PaymentStatusEnum status;

  @JsonKey(name: r'reference', required: true, includeIfNull: true)
  final String? reference;

  @JsonKey(name: r'failureCode', required: true, includeIfNull: true)
  final String? failureCode;

  @JsonKey(name: r'createdAt', required: true, includeIfNull: false)
  final DateTime createdAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Payment &&
          other.id == id &&
          other.method == method &&
          other.amount == amount &&
          other.status == status &&
          other.reference == reference &&
          other.failureCode == failureCode &&
          other.createdAt == createdAt;

  @override
  int get hashCode =>
      id.hashCode +
      method.hashCode +
      amount.hashCode +
      status.hashCode +
      (reference == null ? 0 : reference.hashCode) +
      (failureCode == null ? 0 : failureCode.hashCode) +
      createdAt.hashCode;

  factory Payment.fromJson(Map<String, dynamic> json) =>
      _$PaymentFromJson(json);

  Map<String, dynamic> toJson() => _$PaymentToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum PaymentMethodEnum {
  @JsonValue(r'cash')
  cash(r'cash'),
  @JsonValue(r'bankily')
  bankily(r'bankily'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const PaymentMethodEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum PaymentStatusEnum {
  @JsonValue(r'pending')
  pending(r'pending'),
  @JsonValue(r'confirmed')
  confirmed(r'confirmed'),
  @JsonValue(r'failed')
  failed(r'failed'),
  @JsonValue(r'refunded')
  refunded(r'refunded'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const PaymentStatusEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

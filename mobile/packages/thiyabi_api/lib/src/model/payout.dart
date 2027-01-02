//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'payout.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Payout {
  /// Returns a new [Payout] instance.
  Payout({
    required this.id,

    required this.laundryName,

    required this.cutoffAt,

    required this.orders,

    required this.amount,

    required this.status,

    required this.reference,

    required this.paidAt,

    required this.payoutPhone,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'laundryName', required: true, includeIfNull: false)
  final String laundryName;

  @JsonKey(name: r'cutoffAt', required: true, includeIfNull: false)
  final DateTime cutoffAt;

  @JsonKey(name: r'orders', required: true, includeIfNull: false)
  final int orders;

  // minimum: 0
  @JsonKey(name: r'amount', required: true, includeIfNull: false)
  final int amount;

  @JsonKey(
    name: r'status',
    required: true,
    includeIfNull: false,
    unknownEnumValue: PayoutStatusEnum.unknownDefaultOpenApi,
  )
  final PayoutStatusEnum status;

  @JsonKey(name: r'reference', required: true, includeIfNull: true)
  final String? reference;

  @JsonKey(name: r'paidAt', required: true, includeIfNull: true)
  final DateTime? paidAt;

  /// The Bankily number that receives it.
  @JsonKey(name: r'payoutPhone', required: true, includeIfNull: true)
  final String? payoutPhone;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Payout &&
          other.id == id &&
          other.laundryName == laundryName &&
          other.cutoffAt == cutoffAt &&
          other.orders == orders &&
          other.amount == amount &&
          other.status == status &&
          other.reference == reference &&
          other.paidAt == paidAt &&
          other.payoutPhone == payoutPhone;

  @override
  int get hashCode =>
      id.hashCode +
      laundryName.hashCode +
      cutoffAt.hashCode +
      orders.hashCode +
      amount.hashCode +
      status.hashCode +
      (reference == null ? 0 : reference.hashCode) +
      (paidAt == null ? 0 : paidAt.hashCode) +
      (payoutPhone == null ? 0 : payoutPhone.hashCode);

  factory Payout.fromJson(Map<String, dynamic> json) => _$PayoutFromJson(json);

  Map<String, dynamic> toJson() => _$PayoutToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum PayoutStatusEnum {
  @JsonValue(r'prepared')
  prepared(r'prepared'),
  @JsonValue(r'paid')
  paid(r'paid'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const PayoutStatusEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

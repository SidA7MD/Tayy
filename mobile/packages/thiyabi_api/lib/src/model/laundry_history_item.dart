//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'laundry_history_item.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class LaundryHistoryItem {
  /// Returns a new [LaundryHistoryItem] instance.
  LaundryHistoryItem({
    required this.orderId,

    required this.code,

    required this.readyAt,

    required this.pieces,

    required this.amount,

    required this.payment,
  });

  @JsonKey(name: r'orderId', required: true, includeIfNull: false)
  final String orderId;

  @JsonKey(name: r'code', required: true, includeIfNull: false)
  final String code;

  @JsonKey(name: r'readyAt', required: true, includeIfNull: false)
  final DateTime readyAt;

  @JsonKey(name: r'pieces', required: true, includeIfNull: false)
  final int pieces;

  // minimum: 0
  @JsonKey(name: r'amount', required: true, includeIfNull: false)
  final int amount;

  @JsonKey(
    name: r'payment',
    required: true,
    includeIfNull: false,
    unknownEnumValue: LaundryHistoryItemPaymentEnum.unknownDefaultOpenApi,
  )
  final LaundryHistoryItemPaymentEnum payment;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LaundryHistoryItem &&
          other.orderId == orderId &&
          other.code == code &&
          other.readyAt == readyAt &&
          other.pieces == pieces &&
          other.amount == amount &&
          other.payment == payment;

  @override
  int get hashCode =>
      orderId.hashCode +
      code.hashCode +
      readyAt.hashCode +
      pieces.hashCode +
      amount.hashCode +
      payment.hashCode;

  factory LaundryHistoryItem.fromJson(Map<String, dynamic> json) =>
      _$LaundryHistoryItemFromJson(json);

  Map<String, dynamic> toJson() => _$LaundryHistoryItemToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum LaundryHistoryItemPaymentEnum {
  @JsonValue(r'waiting')
  waiting(r'waiting'),
  @JsonValue(r'prepared')
  prepared(r'prepared'),
  @JsonValue(r'paid')
  paid(r'paid'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const LaundryHistoryItemPaymentEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

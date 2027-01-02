//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'deposit.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Deposit {
  /// Returns a new [Deposit] instance.
  Deposit({
    required this.amount,

    required this.reference,

    required this.cashAtOffice,

    required this.at,
  });

  @JsonKey(name: r'amount', required: true, includeIfNull: false)
  final int amount;

  @JsonKey(name: r'reference', required: true, includeIfNull: false)
  final String reference;

  /// What the office has left.
  @JsonKey(name: r'cashAtOffice', required: true, includeIfNull: false)
  final int cashAtOffice;

  @JsonKey(name: r'at', required: true, includeIfNull: false)
  final DateTime at;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Deposit &&
          other.amount == amount &&
          other.reference == reference &&
          other.cashAtOffice == cashAtOffice &&
          other.at == at;

  @override
  int get hashCode =>
      amount.hashCode +
      reference.hashCode +
      cashAtOffice.hashCode +
      at.hashCode;

  factory Deposit.fromJson(Map<String, dynamic> json) =>
      _$DepositFromJson(json);

  Map<String, dynamic> toJson() => _$DepositToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

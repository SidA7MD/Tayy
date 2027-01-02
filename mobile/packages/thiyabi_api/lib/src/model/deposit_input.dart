//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'deposit_input.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class DepositInput {
  /// Returns a new [DepositInput] instance.
  DepositInput({required this.amount, required this.reference});

  // minimum: 1
  @JsonKey(name: r'amount', required: true, includeIfNull: false)
  final int amount;

  @JsonKey(name: r'reference', required: true, includeIfNull: false)
  final String reference;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DepositInput &&
          other.amount == amount &&
          other.reference == reference;

  @override
  int get hashCode => amount.hashCode + reference.hashCode;

  factory DepositInput.fromJson(Map<String, dynamic> json) =>
      _$DepositInputFromJson(json);

  Map<String, dynamic> toJson() => _$DepositInputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

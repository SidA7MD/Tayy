//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'refund_input.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RefundInput {
  /// Returns a new [RefundInput] instance.
  RefundInput({
    required this.amount,

    required this.reference,

    required this.reason,
  });

  // minimum: 0
  @JsonKey(name: r'amount', required: true, includeIfNull: false)
  final int amount;

  @JsonKey(name: r'reference', required: true, includeIfNull: false)
  final String reference;

  @JsonKey(name: r'reason', required: true, includeIfNull: false)
  final String reason;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RefundInput &&
          other.amount == amount &&
          other.reference == reference &&
          other.reason == reason;

  @override
  int get hashCode => amount.hashCode + reference.hashCode + reason.hashCode;

  factory RefundInput.fromJson(Map<String, dynamic> json) =>
      _$RefundInputFromJson(json);

  Map<String, dynamic> toJson() => _$RefundInputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
